import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/helpers.dart';
import 'package:hms_backoffice/views/item/update_item_screen.dart';
import 'package:intl/intl.dart';

import '../../core/utils/constant.dart';
import '../../models/item/item_response_model.dart';
import '../../widgets/custom/gradient_app_bar.dart';

class CreateItemsScreen extends StatefulWidget {
  final Item? item;
  final bool canEditAndDelete;
  const CreateItemsScreen({super.key, this.item, required this.canEditAndDelete,});

  @override
  State<CreateItemsScreen> createState() => _CreateItemsScreenState();
}

class _CreateItemsScreenState extends State<CreateItemsScreen> {
  bool get isTablet => ScreenUtil().screenWidth > 600;
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    final item = widget.item;
    if (item == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF6F6F6),
        appBar: GradientAppBar(
          title: "Create Items",
          onBack: () => Navigator.of(context).pop(),
        ),
        body: Center(
          child: Text(
            "No item data available",
            style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      appBar: GradientAppBar(
        title: item.itemName.isNotEmpty ? item.itemName : "Item Details",
        onBack: () => Navigator.of(context).pop(),
      ),

      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? (width * 0.03) : (width * 0.04),
              vertical: isTablet ? (height * 0.015) : (height * 0.02),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: item.itemImage.isNotEmpty
                      ? Image.network(
                          "${BaseUrl.imageUrl}${item.itemImage}",
                          height: isTablet ? 24.h : 33.h,
                          width: isTablet ? 24.w : 37.w,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Image.asset(
                              'assets/images/sample_item.png',
                              height: isTablet ? 24.h : 33.h,
                              width: isTablet ? 24.w : 37.w,
                              fit: BoxFit.cover,
                            );
                          },
                        )
                      : Image.asset(
                          'assets/images/sample_item.png',
                          height: isTablet ? 24.h : 44.h,
                          width: isTablet ? 24.w : 49.w,
                          fit: BoxFit.cover,
                        ),
                ),
                SizedBox(width: width * 0.03),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.itemName.isNotEmpty ? item.itemName : "No Name",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        item.description.isNotEmpty
                            ? item.description
                            : "No description",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                      SizedBox(height: height * 0.005),
                      Text(
                        "HSN: ${item.hsnCode.isNotEmpty ? item.hsnCode : "N/A"}",
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 10.sp,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.canEditAndDelete)
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        pushFast(
                          context,
                          UpdateItemScreen(item: widget.item),
                          ms: 100,
                          useRootNavigator: true,
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet
                              ? (width * 0.02)
                              : (width * 0.025),
                          vertical: isTablet
                              ? (height * 0.005)
                              : (height * 0.006),
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECF0FF),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Image.asset(
                              "assets/images/edit_purple.png",
                              height: isTablet ? 12.h : 15.h,
                              width: isTablet ? 12.w : 15.w,
                            ),
                            SizedBox(width: width * 0.01),
                            Text(
                              "Edit",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                color: Color(0xFF475CB2),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // SizedBox(width: width * 0.03),
                    // Container(
                    //   padding: EdgeInsets.symmetric(
                    //     vertical: isTablet
                    //         ? (height * 0.005)
                    //         : (height * 0.006),
                    //     horizontal: isTablet ? (width * 0.008) : (width * 0.01),
                    //   ),
                    //   decoration: BoxDecoration(
                    //     color: Color(0xFFF6F6F6),
                    //     borderRadius: BorderRadius.circular(5.r),
                    //   ),
                    //   child: Icon(
                    //     Icons.more_vert,
                    //     color: Colors.black54,
                    //     size: isTablet ? 14.sp : 18.sp,
                    //   ),
                    // ),
                  ],
                ),
              ],
            ),
          ),

          Container(
            color: Colors.white,
            margin: EdgeInsets.only(top: height * 0.003),
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? (width * 0.03) : (width * 0.04),
              vertical: isTablet ? (height * 0.015) : (height * 0.02),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _detailLabel(
                      context,
                      "Purchase Price",
                      "₹ ${item.purchaseRate.toStringAsFixed(2)}",
                      item.taxId == null ? "Without Tax" : "With Tax",
                    ),
                    _detailLabel(
                      context,
                      "Current Stock",
                      "${item.openingStock.toStringAsFixed(1)} ${item.measurementName}",
                      "",
                    ),
                  ],
                ),
                SizedBox(height: height * 0.015),
                _detailLabel(
                  context,
                  "Stock Value",
                  "₹ ${(item.purchaseRate * item.openingStock).toStringAsFixed(2)}",
                  null,
                ),
                SizedBox(height: height * 0.015),
                _detailLabel(
                  context,
                  "GST Percentage",
                  "${item.gstpercentage?.toStringAsFixed(2) ?? '0.00'}%",
                  null,
                ),
              ],
            ),
          ),

          DefaultTabController(
            length: 2,
            child: Expanded(
              child: Column(
                children: [
                  Container(
                    margin: EdgeInsets.only(top: height * 0.003),
                    color: Colors.white,
                    child: TabBar(
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicatorColor: const Color(0xFF7C9E67),
                      indicatorWeight: 2.5,
                      labelColor: const Color(0xFF7C9E67),
                      unselectedLabelColor: Colors.grey[600],
                      labelStyle: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      unselectedLabelStyle: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w500,
                      ),
                      tabs: const [
                        Tab(text: "Timeline"),
                        Tab(text: "Details"),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildTimelineTab(context, item),
                        _buildDetailsTab(context, item),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineTab(BuildContext context, Item item) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    if (item.timeLine.isEmpty) {
      return Center(
        child: Text(
          "No timeline data available",
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: Colors.grey[600],
          ),
        ),
      );
    }

    return ListView(
      padding: EdgeInsets.all(width * 0.03),
      children: [
        ...item.timeLine
            .map(
              (timelineEvent) =>
                  _timelineEventTile(context, event: timelineEvent),
            )
            .toList(),

        _stockTile(
          context,
          color: Colors.green,
          icon: Icons.add_circle_outline,
          title: "Item Created",
          date: _formatDate(item.createdDate),
          qty: item.openingStock.toStringAsFixed(1),
        ),

        if (item.updatedDate != null && item.updatedDate != item.createdDate)
          _stockTile(
            context,
            color: Colors.blue,
            icon: Icons.edit_outlined,
            title: "Last Updated",
            date: _formatDate(item.updatedDate!),
            qty: item.openingStock.toStringAsFixed(1),
          ),
      ],
    );
  }

  Widget _timelineEventTile(BuildContext context, {required TimeLine event}) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    Color color;
    IconData icon;
    String transactionLabel;

    switch (event.transcationType.toUpperCase()) {
      case "PURCHASE":
        color = Colors.green;
        icon = Icons.shopping_cart_outlined;
        transactionLabel = "Purchase";
        break;
      case "SALE":
        color = Colors.blue;
        icon = Icons.sell_outlined;
        transactionLabel = "Sale";
        break;
      case "ADJUSTMENT":
        color = Colors.orange;
        icon = Icons.adjust_outlined;
        transactionLabel = "Stock Adjustment";
        break;
      default:
        color = Colors.grey;
        icon = Icons.history_outlined;
        transactionLabel = event.transcationType;
    }

    return Container(
      margin: EdgeInsets.only(bottom: height * 0.01),
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.04,
        vertical: height * 0.018,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: isTablet ? 11.sp : 14.sp),
          SizedBox(width: width * 0.03),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transactionLabel,
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  "${event.itemName} • ${event.measurementName}",
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 10.sp,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  _formatDateTime(event.date),
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 10.sp,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "${event.quantity.toStringAsFixed(1)} ${event.measurementName}",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "₹ ${event.unitCost.toStringAsFixed(2)}",
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 10.sp,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                "Total: ₹ ${(event.quantity * event.unitCost).toStringAsFixed(2)}",
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 10.sp,
                  color: Colors.green[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime date) {
    return DateFormat('dd MMM yyyy • HH:mm').format(date);
  }

  Widget _buildTimelineTabWithSorting(BuildContext context, Item item) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    if (item.timeLine.isEmpty) {
      return Center(
        child: Text(
          "No timeline data available",
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: Colors.grey[600],
          ),
        ),
      );
    }

    // Sort timeline events by date (newest first)
    final sortedTimeline = List<TimeLine>.from(item.timeLine)
      ..sort((a, b) => b.date.compareTo(a.date));

    return ListView(
      padding: EdgeInsets.all(width * 0.03),
      children: [
        // Static creation event
        _stockTile(
          context,
          color: Colors.green,
          icon: Icons.add_circle_outline,
          title: "Item Created",
          date: _formatDate(item.createdDate),
          qty: item.openingStock.toStringAsFixed(1),
        ),

        // Dynamic timeline events from API
        ...sortedTimeline
            .map(
              (timelineEvent) =>
                  _timelineEventTile(context, event: timelineEvent),
            )
            .toList(),

        // Last updated event
        if (item.updatedDate != null && item.updatedDate != item.createdDate)
          _stockTile(
            context,
            color: Colors.blue,
            icon: Icons.edit_outlined,
            title: "Last Updated",
            date: _formatDate(item.updatedDate!),
            qty: item.openingStock.toStringAsFixed(1),
          ),
      ],
    );
  }

  Widget _buildDetailsTab(BuildContext context, Item item) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.04,
        vertical: height * 0.015,
      ),
      children: [
        _twoColumnRow(
          context,
          "Item ID",
          item.itemId.toString(),
          "Item Type",
          item.itemType.isNotEmpty ? item.itemType : "N/A",
        ),
        SizedBox(height: height * 0.015),
        _twoColumnRow(
          context,
          "Measurement Unit",
          item.measurementName.isNotEmpty ? item.measurementName : "N/A",
          "HSN Code",
          item.hsnCode.isNotEmpty ? item.hsnCode : "N/A",
        ),
        SizedBox(height: height * 0.015),
        _twoColumnRow(
          context,
          "Minimum Stock Level",
          "${item.minimumStockLevel ?? 'Not set'} ${item.measurementName}",
          "GST Percentage",
          "${item.gstpercentage?.toStringAsFixed(2) ?? '0.00'}%",
        ),
        SizedBox(height: height * 0.015),
        _twoColumnRow(
          context,
          "Status",
          item.status ? "Active" : "Inactive",
          "Measurement ID",
          item.measurementId.toString(),
        ),
        SizedBox(height: height * 0.025),

        // Item Description section
        Text(
          "Item Description",
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: Colors.grey[700],
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: height * 0.005),
        Text(
          item.description.isNotEmpty
              ? item.description
              : "No description available",
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: height * 0.025),

        // Dates section
        _twoColumnRow(
          context,
          "Created Date",
          _formatDate(item.createdDate),
          "Updated Date",
          item.updatedDate != null ? _formatDate(item.updatedDate!) : "N/A",
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  Widget _twoColumnRow(
    BuildContext context,
    String leftLabel,
    String leftValue,
    String rightLabel,
    String rightValue,
  ) {
    final size = MediaQuery.of(context).size;
    final width = size.width;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // LEFT COLUMN
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                leftLabel,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: width * 0.01),
              Text(
                leftValue,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w600,
                  color: leftValue.contains("0") && leftLabel.contains("Stock")
                      ? const Color(0xFF475CB2)
                      : Colors.black,
                ),
              ),
            ],
          ),
        ),

        // RIGHT COLUMN
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                rightLabel,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: width * 0.01),
              Text(
                rightValue,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _detailLabel(
    BuildContext context,
    String title,
    String value,
    String? sub,
  ) {
    final width = MediaQuery.of(context).size.width;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: Color(0xFF4B5563),
          ),
        ),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (sub != null && sub.isNotEmpty)
          Text(
            sub,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              color: Color(0xFF475CB2),
              fontWeight: FontWeight.w500,
            ),
          ),
      ],
    );
  }

  Widget _stockTile(
    BuildContext context, {
    required Color color,
    required IconData icon,
    required String title,
    required String date,
    required String qty,
  }) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Container(
      margin: EdgeInsets.only(bottom: height * 0.01),
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.04,
        vertical: height * 0.018,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: isTablet ? 11.sp : 14.sp),
          SizedBox(width: width * 0.03),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  date,
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                qty,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "Units",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showEditBottomSheet(BuildContext context, Item item) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Edit ${item.itemName}",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 20.h),
              // Add your edit form fields here
              Text("Edit functionality to be implemented"),
              SizedBox(height: 20.h),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Close"),
              ),
            ],
          ),
        );
      },
    );
  }
}
