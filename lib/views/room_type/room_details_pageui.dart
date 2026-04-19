import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/room_type/update_room_type.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/helpers.dart';
import '../../models/room_type/room_type_response_models.dart';
import '../../widgets/custom/edit_delete_buttons.dart';

class RoomTypeDetailsPage extends StatefulWidget {
  final RoomType roomType;
  final bool canEditAndDelete;

  const RoomTypeDetailsPage({super.key, required this.roomType,required this.canEditAndDelete,});

  @override
  State<RoomTypeDetailsPage> createState() => _RoomTypeDetailsPageState();
}

class _RoomTypeDetailsPageState extends State<RoomTypeDetailsPage> {
  bool _isAddonsExpanded = false;
  Widget _buildDetailsHeroImage() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final roomType = widget.roomType;
    final heroTag = 'roomTypeImage_${roomType.roomTypeId}';

    if (roomType.images.isEmpty) {
      return Hero(
        tag: heroTag,
        child: Image.asset(
          'assets/images/rooms.png',
          width: double.infinity,
          height: isTablet ? 90.h : 150.h,
          fit: BoxFit.cover,
        ),
      );
    }

    final primaryImage = roomType.images.firstWhere(
      (img) => img.isPrimary,
      orElse: () => roomType.images[0],
    );

    return CarouselSlider(
      options: CarouselOptions(
        height: isTablet ? 110.h : 150.h,
        viewportFraction: 1.0,
        enlargeCenterPage: false,
        autoPlay: roomType.images.length > 1,
      ),
      items: roomType.images.map((image) {
        return Builder(
          builder: (BuildContext context) {
            return Hero(
              tag: heroTag + (image.isPrimary ? '' : '_${image.imagePath}'),
              child: Image.network(
                '${BaseUrl.imageUrl}${image.imagePath}',
                width: double.infinity,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(child: CircularProgressIndicator());
                },
                errorBuilder: (context, error, stackTrace) {
                  return Image.asset(
                    'assets/images/rooms.png',
                    width: double.infinity,
                    height: isTablet ? 90.h : 150.h,
                    fit: BoxFit.cover,
                  );
                },
              ),
            );
          },
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final primaryImage = widget.roomType.images.isNotEmpty
        ? '${BaseUrl.imageUrl}/${widget.roomType.images.firstWhere((img) => img.isPrimary, orElse: () => widget.roomType.images[0]).imagePath}'
        : 'assets/images/rooms.png';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F4),
      appBar: GradientAppBar(title: "Room Type Details"),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(10.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                      Container(
                        padding: EdgeInsets.all(isTablet ? 6.w : 12.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(5.r),
                            child: _buildDetailsHeroImage(),
                          ),
                          SizedBox(height: 10.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.roomType.roomTypeName,
                                      style: TextStyle(
                                        fontSize: isTablet ? 7.sp : 12.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(width: 5.w),
                                    Text(
                                      "Code: ${widget.roomType.roomTypeCode}",
                                      style: TextStyle(
                                        fontSize: isTablet ? 7.sp : 12.sp,
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  SizedBox(height: 4.h),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: widget.roomType.status
                                          ? const Color(0xFFE9F8EC)
                                          : const Color(0xFFFDECEA),
                                      borderRadius: BorderRadius.circular(8.r),
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8.w,
                                      vertical: 4.h,
                                    ),
                                    child: Text(
                                      widget.roomType.status
                                          ? "Active"
                                          : "Inactive",
                                      style: TextStyle(
                                        fontSize: isTablet ? 7.sp : 12.sp,
                                        color: widget.roomType.status
                                            ? Colors.green.shade700
                                            : Colors.red.shade700,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 1.h),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    "₹ ${widget.roomType.basePrice.toStringAsFixed(2)}",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.green,
                                    ),
                                  ),
                                  const Spacer(),
                                ],
                              ),
                              SizedBox(height: 2.h),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Image.asset(
                                        'assets/images/dirper.png',
                                        height: isTablet ? 10.sp : 15.sp,
                                        width: isTablet ? 10.sp : 15.sp,
                                      ),
                                      SizedBox(width: 4.w),
                                      Text(
                                        "Adult - ${widget.roomType.adultCount}",
                                        style: TextStyle(
                                          fontSize: isTablet ? 6.sp : 10.sp,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Image.asset(
                                        'assets/images/baby_image.png',
                                        height: isTablet ? 10.sp : 15.sp,
                                        width: isTablet ? 10.sp : 15.sp,
                                      ),
                                      SizedBox(width: 4.w),
                                      Text(
                                        "Children - ${widget.roomType.childCount}",
                                        style: TextStyle(
                                          fontSize: isTablet ? 6.sp : 10.sp,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (widget.roomType.squareFeet.isNotEmpty)
                                  Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE0F7FA),
                                      borderRadius: BorderRadius.circular(4.r),
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 4.w,
                                      vertical: 3.h,
                                    ),
                                    child: Text(
                                      '${widget.roomType.squareFeet} sq ft',
                                      style: TextStyle(
                                        fontSize: isTablet ? 7.sp : 9.sp,
                                        color: const Color(0xFF007B8F),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          if (widget.roomType.description.isNotEmpty)
                            Padding(
                              padding: EdgeInsets.only(top: 6.h),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(minWidth: double.infinity),
                                  child: Text(
                                    widget.roomType.description.trim(),
                                    textAlign: TextAlign.left,
                                    softWrap: true,
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 11.sp,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (widget.canEditAndDelete)
                          SizedBox(height: 10.h),
                          EditDeleteButtons(
                            onEdit: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      UpdateRoomType(roomType: widget.roomType),
                                ),
                              );
                            },
                            onDelete: () {
                              print(
                                "Delete tapped for room type: ${widget.roomType.roomTypeId}",
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 8.h),
                    if (widget.roomType.taxes.isNotEmpty)
                      Container(
                        padding: EdgeInsets.all(isTablet ? 8.w : 12.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        width: double.infinity,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Applicable Taxes",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Wrap(
                              spacing: 8.w,
                              children: widget.roomType.taxes.map((tax) {
                                return _buildTag(
                                  "${tax.taxName} (${tax.taxPercentage}%)",
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    SizedBox(height: 8.h),
                    if (widget.roomType.addon.isNotEmpty)
                      Container(
                        padding: EdgeInsets.all(isTablet ? 8.w : 12.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        width: double.infinity,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Add On's",
                              style: TextStyle(
                                fontSize:  isTablet ? 8.sp :12.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            if (widget.roomType.addon.isNotEmpty)
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final addons = widget.roomType.addon;
                                  final itemsToShow = _isAddonsExpanded
                                      ? addons.length
                                      : 2;

                                  return Column(
                                    children: [
                                      ConstrainedBox(
                                        constraints: BoxConstraints(
                                          maxHeight: _isAddonsExpanded
                                              ? double.infinity
                                              : 150.h,
                                        ),
                                        child: ListView.builder(
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          itemCount: addons.length > 2
                                              ? itemsToShow
                                              : addons.length,
                                          itemBuilder: (context, index) {
                                            final addon = addons[index];
                                            return Container(
                                              margin: EdgeInsets.only(
                                                bottom: 10.h,
                                              ),
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 12.w,
                                                vertical: 12.h,
                                              ),
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(5.r),
                                                color: Colors.white,
                                                border: Border.all(
                                                  color: const Color(
                                                    0xFFE9E9E9,
                                                  ),
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          addon.addOnName,
                                                          style: TextStyle(
                                                            fontSize:  isTablet ? 6.sp :12.sp,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                          ),
                                                        ),
                                                        Text(
                                                          addon.description,
                                                          style: TextStyle(
                                                            fontSize:  isTablet ? 6.sp :12.sp,
                                                            color: Colors
                                                                .grey
                                                                .shade600,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  SizedBox(width: 8.w),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .end,
                                                      children: [
                                                        Text(
                                                          "₹${addon.price.toStringAsFixed(2)}",
                                                          style: TextStyle(
                                                            color: const Color(
                                                              0xFF14BA6D,
                                                            ),
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            fontSize:  isTablet ? 6.sp :12.sp,
                                                          ),
                                                        ),
                                                        Text(
                                                          "per service",
                                                          style: TextStyle(
                                                            fontSize:  isTablet ? 6.sp :12.sp,
                                                            color: Colors
                                                                .grey
                                                                .shade600,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                      if (addons.length > 2)
                                        InkWell(
                                          onTap: () {
                                            setState(() {
                                              _isAddonsExpanded =
                                                  !_isAddonsExpanded;
                                            });
                                          },
                                          child: Text(
                                            _isAddonsExpanded
                                                ? "... show less"
                                                : "... show more",
                                            style: TextStyle(
                                              color: Colors.blue,
                                              fontSize: isTablet ? 7.sp : 12.sp,
                                            ),
                                          ),
                                        ),
                                    ],
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                    SizedBox(height: 8.h),
                    if (widget.roomType.roomTypeAmenity.isNotEmpty)
                      Container(
                        padding: EdgeInsets.all(isTablet ? 6.w : 12.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        width: double.infinity,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Room Amenities",
                              style: TextStyle(
                                fontSize:  isTablet ? 7.sp :12.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Wrap(
                              spacing: 8.w,
                              runSpacing: 8.h,
                              children: widget.roomType.roomTypeAmenity
                                  .where((a) => a.amenityStatus).map(
                                    (amenity) => _buildAmenity(amenity.amenityName),).toList(),
                            ),
                          ],
                        ),
                      ),
                    SizedBox(height: 30.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String text) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      padding: isTablet
          ? EdgeInsets.symmetric(horizontal: 5.w, vertical: 3.h)
          : EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: const Color(0xFFE6F8FF),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: isTablet ? 7.sp :12.sp, color: Colors.black87),
      ),
    );
  }

  Widget _buildAmenity(String text) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      padding: isTablet
          ? EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h)
          : EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9E6),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: isTablet ? 6.sp : 12.sp, color: Colors.black87),
      ),
    );
  }
}
