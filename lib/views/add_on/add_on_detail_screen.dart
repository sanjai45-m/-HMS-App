import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hms_backoffice/views/add_on/update_addon_screen.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../models/addon/addon_model_with_pagination.dart';

class AddOnDetailScreen extends StatelessWidget {
  final AddOnModel addOn;
  final bool canEditAndDelete;

  const AddOnDetailScreen({super.key, required this.addOn, required this.canEditAndDelete,});

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return "${date.day} ${_getMonthName(date.month)} ${date.year}";
    } catch (e) {
      return "Unknown Date";
    }
  }

  String _getMonthName(int month) {
    const months = [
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
    return months[month - 1];
  }

  String _getRoomTypesText(List<MappedAddon> mappedAddons) {
    if (mappedAddons.isEmpty) return 'No room types';

    final allNames = mappedAddons.expand((addon) => addon.names).toList();
    if (allNames.isEmpty) return 'No room types';

    if (allNames.length <= 2) {
      return allNames.join(', ');
    }

    return '${allNames.take(2).join(', ')} +${allNames.length - 2} more';
  }

  Color get _statusBg =>
      addOn.status ? const Color(0xFFF4FFF1) : const Color(0xFFFFF1F1);
  Color get _statusBorder =>
      addOn.status ? const Color(0xFFD7F2CD) : const Color(0xFFF8C8C8);
  Color get _statusText =>
      addOn.status ? const Color(0xFF1FA155) : const Color(0xFFD32F2F);

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        // Format dates
        final createdOn = _formatDate(addOn.createdDate);
        final updatedOn = addOn.updatedDate != null
            ? _formatDate(addOn.updatedDate!)
            : "Not updated";

        // Format taxes
        final taxes = addOn.tax
            .map((tax) => "${tax.taxName} (${tax.taxPercentage}%)")
            .toList();

        // Get category text
        final category = _getRoomTypesText(addOn.mappedAddons);

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            textTheme: GoogleFonts.interTextTheme(Theme.of(context).textTheme),
          ),
          home: Scaffold(
            backgroundColor: const Color(0xFFF4F5F4),
            appBar: PreferredSize(
              preferredSize: Size.fromHeight(80.h),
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
                      onTap: () => Navigator.pop(context),
                      child: Image.asset(
                        'assets/images/white_back_button.png',
                        width: isTablet ? 20.w : 26.w,
                        height: isTablet ? 20.h : 26.h,
                        fit: BoxFit.contain,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        "Add-On Details",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: isTablet ? 8.sp : 13.sp,
                        ),
                      ),
                    ),
                    SizedBox(width: isTablet ? 20.w : 26.w),
                  ],
                ),
              ),
            ),
            body: SingleChildScrollView(
              padding: EdgeInsets.only(bottom: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    color: Colors.white,
                    padding: EdgeInsets.only(bottom: 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ───────────── HEADER ROW ─────────────
                        Padding(
                          padding: EdgeInsets.only(
                            left: 16.w,
                            right: 16.w,
                            top: 10.h,
                            bottom: 2.h,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  addOn.addOnName,
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF121319),
                                  ),
                                ),
                              ),
                              if(canEditAndDelete)
                                Container(
                                  width: isTablet ? 50.w : 70.w,
                                  height: isTablet ? 22.h : 25.h,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: isTablet ? 6.w : 10.w,
                                    vertical: 6.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEEF2FF),
                                    borderRadius: BorderRadius.circular(5.r),
                                  ),
                                  child: GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => AddOnUpdateScreen(
                                            addOnId: addOn.addOnId,
                                            name: addOn.addOnName,
                                            category: category,
                                            price: addOn.displayPrice.replaceAll(
                                              '₹',
                                              '',
                                            ),
                                            description: addOn.description ?? "",
                                            status: addOn.status,
                                            branchId: addOn.branchId,
                                            taxJson: _convertTaxToJson(addOn.tax),
                                          ),
                                        ),
                                      );
                                    },
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Image.asset(
                                          'assets/images/edit.png',
                                          width: isTablet ? 11.w : 13.w,
                                          height: isTablet ? 11.h : 13.h,
                                          color: const Color(0xFF4260BA),
                                          errorBuilder: (_, __, ___) => Icon(
                                            Icons.edit_outlined,
                                            size: 15.sp,
                                            color: const Color(0xFF4260BA),
                                          ),
                                        ),
                                        SizedBox(width: 6.w),
                                        Text(
                                          "Edit",
                                          style: TextStyle(
                                            fontSize: isTablet ? 7.sp : 13.sp,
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
                        ),

                        Transform.translate(
                          offset: Offset(0, -5.h),
                          child: Padding(
                            padding: EdgeInsets.only(
                              left: 16.w,
                              right: 16.w,
                              bottom: 4.h,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Category: $category",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF5C5F62),
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  addOn.displayPrice,
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 14.sp,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF1FA155),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Divider(
                          color: const Color(0xFFE0E0E0),
                          thickness: 1,
                          height: 0,
                        ),
                        // ───────────── DESCRIPTION / STATUS / TAXES ─────────────
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 10.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(10.r),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Description:",
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFF4B5563),
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                (addOn.description != null && addOn.description!.trim().isNotEmpty)
                                    ? addOn.description!
                                    : "NA",
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: 10.h),

                              Text(
                                "Status",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF4B5563),
                                ),
                              ),
                              SizedBox(height: 6.h),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 5.h,
                                ),
                                decoration: BoxDecoration(
                                  color: _statusBg,
                                  borderRadius: BorderRadius.circular(5.r),
                                  border: Border.all(
                                    color: _statusBorder,
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  addOn.status ? "Active" : "Inactive",
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.sp : 12.sp,
                                    fontWeight: FontWeight.w600,
                                    color: _statusText,
                                    height: 1.2,
                                  ),
                                ),
                              ),
                              SizedBox(height: 8.h),

                              // ───────────── CREATED / UPDATED ─────────────
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildInfo(
                                      "Created On",
                                      createdOn,
                                      isTablet,
                                    ),
                                  ),
                                  SizedBox(width: 40.w),
                                  Expanded(
                                    child: _buildInfo(
                                      "Last Updated On",
                                      updatedOn,
                                      isTablet,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 10.h),

                              // ───────────── TAXES ─────────────
                              Text(
                                "Applicable Taxes",
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                  color: const Color(0xFF423E3E),
                                ),
                              ),
                              SizedBox(height: 8.h),
                              taxes.isNotEmpty
                                  ? Wrap(
                                spacing: 8.w,
                                runSpacing: 8.h,
                                children: taxes
                                    .map(
                                      (tax) => Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 6.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEFFDFF),
                                      borderRadius:
                                      BorderRadius.circular(8.r),
                                    ),
                                    child: Text(
                                      tax,
                                      style: TextStyle(
                                        fontSize: isTablet
                                            ? 8.sp
                                            : 12.sp,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(
                                          0xFF121319,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                                    .toList(),
                              )
                                  : Text(
                                "No taxes applied",
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                  color: const Color(0xFF666666),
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
            ),
          ),
        );
      },
    );
  }

  String _convertTaxToJson(List<AddOnTax> taxes) {
    // Convert tax list to JSON string format that your update screen expects
    final taxList = taxes
        .map(
          (tax) => {
        'taxId': tax.taxId,
        'taxName': tax.taxName,
        'taxPercentage': tax.taxPercentage,
      },
    )
        .toList();

    return jsonEncode(taxList); // Or use jsonEncode if you import dart:convert
  }

  Widget _buildInfo(String title, String value, bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 12.sp,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF4B5563),
          ),
        ),
        SizedBox(height: 3.h),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 10.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
