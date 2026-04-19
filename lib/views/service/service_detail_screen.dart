import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/views/service/update_services_screen.dart';

import '../../models/service/get_service_model.dart';
import '../../widgets/custom/gradient_app_bar.dart';

class ServiceDetailScreen extends StatelessWidget {
  final ServiceModel service;
  final bool canEditAndDelete;
  const ServiceDetailScreen({super.key, required this.service, required this.canEditAndDelete});

  Color get _statusBg =>
      service.status ? const Color(0xFFE9F9E5) : const Color(0xFFFFE5E5);
  Color get _statusBorder =>
      service.status ? const Color(0xFFB7E5AF) : const Color(0xFFF2CDCD);
  Color get _statusText =>
      service.status ? const Color(0xFF2E7D32) : const Color(0xFFB3261E);
  String get _statusDisplay => service.status ? "Active" : "Inactive";

  String _formatDate(DateTime? date) {
    if (date == null) {
      return "N/A";
    }
    final months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return "${date.day} ${months[date.month - 1]} ${date.year}";
  }

  Map<String, dynamic> _getServiceDataForUpdate() {
    List<int> taxIds = service.tax.map((tax) => tax.taxId).toList();

    return {
      'serviceId': service.serviceId,
      'serviceName': service.serviceName,
      'code': service.code,
      'description': service.description,
      'isFreeService': service.isFreeService,
      'status': service.status,
      'serviceCost': service.serviceCost,
      'serviceCategoryId': service.serviceCategoryId,
      'taxJson': json.encode(taxIds),
      'taxList': service.tax,
    };
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F4),
      appBar: GradientAppBar(
        title: "Service Details",
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      service.serviceName,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF121319),
                      ),
                    ),
                  ),
                  if (canEditAndDelete)
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => UpdateServiceScreen(
                                serviceData: _getServiceDataForUpdate(),
                              ),
                            ),
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEEF2FF),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Row(
                            children: [
                              Image.asset(
                                'assets/images/edit.png',
                                width: isTablet ? 10.w : 14.w,
                                height: isTablet ? 10.h : 14.h,
                                color: const Color(0xFF4260BA),
                                errorBuilder: (_, __, ___) => Icon(
                                  Icons.edit_outlined,
                                  size: 12.sp,
                                  color: const Color(0xFF4260BA),
                                ),
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                "Edit",
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF4260BA),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 6.h),

              Text(
                "Category: ${service.serviceCategoryName}",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF5C5F62),
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                service.formattedPrice,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2E7D32),
                ),
              ),
              SizedBox(height: 14.h),
              if (service.code != null && service.code!.isNotEmpty) ...[
                Text(
                  "Service Code:",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF121319),
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  service.code!,
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF4260BA),
                    fontStyle: FontStyle.italic,
                  ),
                ),
                SizedBox(height: 14.h),
              ],
              if (service.isFreeService) ...[
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: isTablet ? 3.h : 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9F9E5),
                    borderRadius: BorderRadius.circular(4.r),
                    border: Border.all(color: const Color(0xFFB7E5AF)),
                  ),
                  child: Text(
                    "Free Service",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2E7D32),
                    ),
                  ),
                ),
                SizedBox(height: 14.h),
              ],
              if (service.description.isNotEmpty) ...[
                Text(
                  "Description:",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF121319),
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  service.description,
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF121319),
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 16.h),
              ],
              Text(
                "Status",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF121319),
                ),
              ),
              SizedBox(height: 6.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: isTablet ? 2.h : 4.h,),
                decoration: BoxDecoration(
                  color: _statusBg,
                  borderRadius: BorderRadius.circular(4.r),
                  border: Border.all(color: _statusBorder),
                ),
                child: Text(
                  _statusDisplay,
                  style: TextStyle(
                    fontSize:isTablet ? 7.sp : 12.sp,
                    fontWeight: FontWeight.w600,
                    color: _statusText,
                  ),
                ),
              ),
              SizedBox(height: 20.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildInfo("Created On", _formatDate(service.createdDate)),
                  _buildInfo(
                    "Last Updated On",
                    _formatDate(service.updatedDate),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              Text(
                "Applicable Taxes",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF121319),
                ),
              ),
              SizedBox(height: 8.h),
              if (service.tax.isEmpty)
                Text(
                  "No taxes applied",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF888888),
                  ),
                )
              else
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: service.tax
                      .map(
                        (tax) => Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2F4F7),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tax.taxName,
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF121319),
                                ),
                              ),
                              Text(
                                "${tax.taxPercentage}%",
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 11.sp,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF666666),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
              color: const Color(0xFF121319),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
              color: isTotal
                  ? const Color(0xFF2E7D32)
                  : const Color(0xFF121319),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfo(String title, String value) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF121319),
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF121319),
          ),
        ),
      ],
    );
  }

  void _showDeletePopup(BuildContext context) {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return SafeArea(
          top: false,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(13.r),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Delete Service",
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      "Are you sure you want to delete '${service.serviceName}'? It will be removed from linked bookings or packages.",
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF5B6375),
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              height: 38.h,
                              margin: EdgeInsets.only(right: 8.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE4E4E4),
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                              child: Center(
                                child: Text(
                                  "No, Keep",
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              _deleteService(context);
                            },
                            child: Container(
                              height: 38.h,
                              decoration: BoxDecoration(
                                color: const Color(0xFF75985E),
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                              child: Center(
                                child: Text(
                                  "Yes, Delete",
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                top: -55.h,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 40.w,
                    height: 40.h,
                    decoration: const BoxDecoration(
                      color: Color(0xFF3A3C43),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(Icons.close, color: Colors.white, size: 22),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _deleteService(BuildContext context) async {
    Navigator.pop(context);
    ToastService.showSuccess(context, "Service deleted successfully");

    Navigator.pop(context);
  }
}
