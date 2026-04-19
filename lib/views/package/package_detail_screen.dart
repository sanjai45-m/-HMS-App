import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/core/utils/helpers.dart';
import 'package:hms_backoffice/models/package/package_response_model.dart';
import 'package:hms_backoffice/views/package/package_management_screen.dart';
import 'package:hms_backoffice/views/package/update_package_screen.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';

import '../../core/utils/constant.dart';

class PackageDetailScreen extends StatelessWidget {
  final PackageModel package;
  final bool canEditAndDelete;

  const PackageDetailScreen({
    super.key,
    required this.package,
    required this.canEditAndDelete,
  });

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final Color statusBg = package.status == true
        ? const Color(0xFFE9F9E5)
        : const Color(0xFFFFE5E5);
    final Color statusText = package.status == true
        ? const Color(0xFF2E7D32)
        : const Color(0xFFB3261E);

    final hasDiscount = package.discounts?.isNotEmpty ?? false;
    final discountPercent = hasDiscount
        ? package.discounts!.first.discountPercentage
        : 0;
    final discountPrice = hasDiscount
        ? package.discounts!.first.discountAmount
        : 0;

    // final String finalPrice = hasDiscount && discountPrice > 0
    //     ? "₹${(package.packagePricePerPerson - discountPrice).toStringAsFixed(0)}"
    //     : "₹${package.packagePricePerPerson.toStringAsFixed(0)}";

    final String finalPrice = "${package.totalAmountWithTax}";

    final String originalPrice = hasDiscount && discountPrice > 0
        ? "₹${package.packagePricePerPerson.toStringAsFixed(0)}"
        : "";

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => PackageManagementScreen()),
          );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F5F4),

        appBar: GradientAppBar(
          title: "Package Details",
          onBack: () => Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => PackageManagementScreen()),
          ),
        ),

        // ─────────── BODY ───────────
        body: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16.w),
                decoration: const BoxDecoration(color: Colors.white),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ────── TITLE ROW ──────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            package.packageName,
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 16.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1E1E1E),
                            ),
                          ),
                        ),
                        if (canEditAndDelete)
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  pushFast(
                                    context,
                                    UpdatePackageScreen(
                                      package: package,
                                      canEditAndDelete: canEditAndDelete,
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: isTablet ? 8.w : 10.w,
                                    vertical: isTablet ? 4.h : 6.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F3FF),
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                  child: Row(
                                    children: [
                                      Image.asset(
                                        'assets/images/edit.png',
                                        height: isTablet ? 12.h : 16.h,
                                        width: isTablet ? 12.h : 16.h,
                                        color: const Color(0xFF1565C0),
                                      ),
                                      SizedBox(width: 4.w),
                                      Text(
                                        "Edit",
                                        style: TextStyle(
                                          color: const Color(0xFF1565C0),
                                          fontSize: isTablet ? 7.sp : 12.sp,
                                          fontWeight: FontWeight.w500,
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

                    SizedBox(height: 14.h),

                    // ────── CATEGORY ──────
                    Text(
                      "Package Category:",
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 13.sp,
                        color: Colors.black,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      package.packageCategoryName,
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 13.sp,
                        color: const Color(0xFF5B6375),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    SizedBox(height: 5.h),

                    Container(
                      child: Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            color: const Color(0xFFF57C00),
                            size: isTablet ? 11.sp : 13.sp,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            "${package.numberOfDays} Days",
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 12.sp,
                              color: const Color(0xFF5B6375),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 10.h),

                    // ────── CHIPS ROW ──────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _detailChip(
                          "Status",
                          package.status == true ? "Active" : "Inactive",
                          statusBg,
                          statusText,
                        ),

                        _detailChip(
                          "Person count",
                          package.maximumNoOfPerson.toString(),
                          const Color(0xFFE8F3FF),
                          const Color(0xFF1565C0),
                        ),
                        _detailChip(
                          "Price per person",
                          finalPrice,
                          const Color(0xFFE9F9E5),
                          const Color(0xFF3B7A57),
                        ),
                      ],
                    ),

                    if (originalPrice.isNotEmpty) ...[
                      SizedBox(height: 8.h),
                      Text(
                        "Original Price: $originalPrice",
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 12.sp,
                          color: const Color(0xFF999999),
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],

                    SizedBox(height: 10.h),

                    if (package.inclusions?.isNotEmpty == true) ...[
                      _buildListSection(
                        "Inclusions",
                        package.inclusions!
                            .map((inc) => "• ${inc.inclusionstext}")
                            .toList(),
                      ),
                    ],

                    if (package.exclusions?.isNotEmpty == true) ...[
                      _buildListSection(
                        "Exclusions",
                        package.exclusions!
                            .map((exc) => "• ${exc.exclusiontext}")
                            .toList(),
                        isYellow: true,
                      ),
                    ],

                    if (package.taxes?.isNotEmpty == true) ...[
                      _buildListSection(
                        "Applicable Taxes",
                        package.taxes!
                            .map(
                              (tax) =>
                                  "• ${tax.taxName} - ${tax.taxPercentage}%",
                            )
                            .toList(),
                      ),
                    ],

                    // ────── QUICK ITINERARY ──────
                    if (package.quickItinerary?.isNotEmpty == true) ...[
                      _buildTextSection(
                        "Quick Itinerary",
                        package.quickItinerary!,
                      ),
                    ],

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _dateField(
                          "Created On",
                          _formatDate(package.createdDate),
                        ),
                        _dateField(
                          "Last Updated On",

                          package.updatedDate != null
                              ? _formatDate(package.updatedDate!)
                              : "N/A",
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
              if (package.itinerary.isNotEmpty) ...[
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  child: Row(
                    children: [
                      Image.asset(
                        "assets/images/amenity_name.png",
                        height: isTablet ? 12.h : 16.h,
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        "Itinerary Details",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.h),
                ItineraryDetailsCard(itinerary: package.itinerary),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ─────────── CHIP WIDGET ───────────
  Widget _detailChip(String label, String value, Color bg, Color textColor) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 12.sp,
            color: const Color(0xFF5B6375),
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 6.h),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: isTablet ? 8.w : 12.w,
            vertical: isTablet ? 3.h : 5.h,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(6.r),
          ),
          child: Text(
            value,
            style: TextStyle(
              color: textColor,
              fontSize: isTablet ? 7.sp : 12.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ─────────── DATE FIELD ───────────
  Widget _dateField(String title, String date) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 12.sp,
              color: const Color(0xFF5B6375),
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            date,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 13.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSection(String title, List<Widget> priceRows) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 14.sp,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        SizedBox(height: 8.h),
        ...priceRows,
      ],
    );
  }

  Widget _priceRow(String label, String value, {bool isBold = false}) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 12.sp,
              color: const Color(0xFF5B6375),
              fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 12.sp,
              color: Colors.black,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListSection(
    String title,
    List<String> items, {
    bool isYellow = false,
  }) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 14.sp,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(5.r)),
          child: Wrap(
            spacing: 8.w,
            children: items
                .map(
                  (item) => Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 5.h,
                    ),
                    decoration: BoxDecoration(
                      color: isYellow
                          ? const Color(0xFFFFFCEF)
                          : const Color(0xFFEFFDFF),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      item.startsWith("• ") ? item.substring(2) : item,
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 12.sp,
                        color: const Color(0xFF403D3D),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  // ─────────── TEXT SECTION ───────────
  Widget _buildTextSection(String title, String content) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 14.sp,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          content,
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 12.sp,
            color: const Color(0xFF5B6375),
            height: 1.4,
          ),
        ),
      ],
    );
  }

  // ─────────── DATE FORMATTER ───────────
  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return "${date.day} ${_getMonthName(date.month)} ${date.year}";
    } catch (e) {
      return "NA";
    }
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

  // ─────────── DELETE POPUP ───────────
  void _showDeletePopup(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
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
                      "Delete Package",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 14.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      "Are you sure you want to delete '${package.packageName}'? This action cannot be undone.",
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 12.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF5B6375),
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              height: isTablet ? 32.h : 38.h,
                              margin: EdgeInsets.only(right: 8.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE4E4E4),
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                              child: Center(
                                child: Text(
                                  "No, Keep",
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.sp : 12.sp,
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
                              Navigator.pop(context);
                              // TODO: Implement delete functionality
                              ToastService.showSuccess(
                                context,
                                "${package.packageName} deleted successfully",
                              );
                            },
                            child: Container(
                              height: isTablet ? 32.h : 38.h,
                              decoration: BoxDecoration(
                                color: const Color(0xFF75985E),
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                              child: Center(
                                child: Text(
                                  "Yes, Delete",
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.sp : 12.sp,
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
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: isTablet ? 12 : 22,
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
}

class ItineraryDetailsCard extends StatelessWidget {
  final List<Itinerary> itinerary;

  const ItineraryDetailsCard({super.key, required this.itinerary});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;

    return Column(
      children: itinerary
          .map((item) => _buildItineraryItem(item, width))
          .toList(),
    );
  }

  Widget _buildItineraryItem(Itinerary item, double width) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    // Optional: Use a placeholder if no image
    final imageUrl =
        item.itineraryImagePath != null && item.itineraryImagePath!.isNotEmpty
        ? "${BaseUrl.imageUrl}${item.itineraryImagePath}"
        : "https://via.placeholder.com/60x50?text=No+Image";

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTablet ? width * 0.03 : width * 0.04),
      margin: EdgeInsets.only(bottom: 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: Image.network(
                  imageUrl,
                  width: isTablet ? 45.w : 60.w,
                  height: isTablet ? 40.h : 50.h,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: isTablet ? 45.w : 60.w,
                      height: isTablet ? 40.h : 50.h,
                      color: const Color(0xFFF1F1F1),
                      child: const Icon(
                        Icons.image_not_supported,
                        size: 20,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),
              ),
              SizedBox(width: width * 0.04),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.dayHeading != null && item.dayHeading!.isNotEmpty)
                      Text(
                        item.dayHeading!,
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 11.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF4B5563),
                        ),
                      ),
                    if (item.dayHeading != null && item.dayHeading!.isNotEmpty)
                      SizedBox(height: 4.h),
                    Text(
                      "Day ${item.day}",
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                "Day ${item.day.toString().padLeft(2, '0')}",
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 12.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.green,
                ),
              ),
            ],
          ),
          if (item.dayDescription != null &&
              item.dayDescription!.isNotEmpty) ...[
            SizedBox(height: width * 0.03),
            Text(
              "Description",
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 12.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF4B5563),
              ),
            ),
            SizedBox(height: width * 0.02),
            Text(
              item.dayDescription!,
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 11.sp,
                color: const Color(0xFF383A41),
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
