import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../models/tax/tax_model.dart';
import 'update_tax_screen.dart';
import '../../widgets/custom/gradient_app_bar.dart';

class TaxDetailScreen extends StatefulWidget {
  final String taxId;
  final String taxName;
  final String percentage;
  final String status;
  final String description;
  final String createdOn;
  final String updatedOn;
  final List<MappedTax> mappedTaxes;
  final bool canEditAndDelete;

  const TaxDetailScreen({
    super.key,
    required this.taxId,
    required this.taxName,
    required this.percentage,
    required this.status,
    required this.description,
    required this.createdOn,
    required this.updatedOn,
    required this.mappedTaxes,
    required this.canEditAndDelete,
  });

  @override
  State<TaxDetailScreen> createState() => _TaxDetailScreenState();
}

class _TaxDetailScreenState extends State<TaxDetailScreen> {
  late List<bool> _expanded;
  bool get isTablet => ScreenUtil().screenWidth > 600;

  @override
  void initState() {
    super.initState();
    final int len = widget.mappedTaxes.length;
    _expanded = List<bool>.generate(len, (index) => index == 0);
  }

  // Navigate to Update Tax Screen
  void _navigateToUpdateTax() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UpdateTaxScreen(
          taxId: widget.taxId,
          currentName: widget.taxName,
          currentPercentage: widget.percentage,
          currentDescription: widget.description,
          currentStatus: widget.status.toLowerCase() == "active",
        ),
      ),
    ).then((value) {
      if (value == true) {
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F4),
      appBar: const GradientAppBar(
        title: "Tax Details",
      ),
      body: Column(
        children: [

          // ───────────── BODY CONTENT ─────────────
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    color: Colors.white,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.taxName,
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 15.sp,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF121319),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (widget.canEditAndDelete)
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: _navigateToUpdateTax, // Updated to use the navigation function
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: isTablet ? 8.w : 10.w,
                                        vertical: isTablet ? 3.h : 5.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFECF0FF),
                                        borderRadius: BorderRadius.circular(5.r),
                                      ),
                                      child: Row(
                                        children: [
                                          Image.asset(
                                            "assets/images/puredit.png",
                                            height: isTablet ? 12.h : 15.h,
                                          ),
                                          SizedBox(width: 4.w),
                                          Text(
                                            "Edit",
                                            style: TextStyle(
                                              fontSize:
                                              isTablet ? 7.sp : 12.sp,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFF475CB2),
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
                        ),
                        SizedBox(height: isTablet ? 10.h : 16.h),
                        const Divider(color: Color(0xFFE0E0E0), height: 1),
                        SizedBox(height: isTablet ? 10.h : 16.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _infoBlock("Status", "", isStatus: true),
                                  ),
                                  SizedBox(width: 2.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        _labelText("Percentage"),
                                        SizedBox(height: 6.h),
                                        _percentageChip(widget.percentage),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: isTablet ? 10.h : 16.h),

                              // Description below status
                              _infoBlock(
                                  "Description",
                                  widget.description.isEmpty ? "NA" : widget.description),
                              SizedBox(height: isTablet ? 10.h : 16.h),

                              // Dates row
                              Row(
                                children: [
                                  Expanded(
                                    child: _highlightedDateBlock(
                                      "Created On",
                                      widget.createdOn,
                                    ),
                                  ),
                                  SizedBox(width: 16.w),
                                  Expanded(
                                    child: _highlightedDateBlock(
                                      "Last Updated On",
                                      widget.updatedOn,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: isTablet ? 10.h : 16.h),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 14.h),

                  // ───────────── TAX INFO TITLE ─────────────
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          height: isTablet ? 22.w : 28.w,
                          width: isTablet ? 22.w : 28.w,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE9F4F3),
                            shape: BoxShape.circle,
                          ),
                          child:  Icon(
                            Icons.info_outline,
                            size: isTablet ? 14 : 20,
                            color: Color(0xFF0F766E),
                          ),
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          "Tax Applied to Items Listed Below",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF666666),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 16.h),

                  // ───────────── CATEGORY SECTIONS ─────────────
                  ..._buildCategoriesFromMappedTaxes(),

                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ... rest of your existing helper methods remain the same
  List<Widget> _buildCategoriesFromMappedTaxes() {
    if (widget.mappedTaxes.isEmpty) return [];
    return widget.mappedTaxes.asMap().entries.map((entry) {
      final int idx = entry.key;
      final MappedTax mt = entry.value;
      final String title = (mt.title ?? 'Untitled');
      final List<String> names = (mt.names ?? <String>[]);
      final String subtitle = names.isEmpty ? "No items assigned" : "${names.length} item${names.length > 1 ? 's' : ''} assigned";
      return Padding(
        padding: EdgeInsets.only(bottom: 0),
        child: _buildCategory(
          index: idx,
          image: _imageForTitle(title),
          title: title,
          subtitle: subtitle,
          items: names,
        ),
      );
    }).toList();
  }

  String _imageForTitle(String title) {
    final t = title.toLowerCase();
    if (t.contains('addon') || t.contains('add-on') || t.contains('add on')) {
      return "assets/images/tax_addon.png";
    } else if (t.contains('package')) {
      return "assets/images/tax_package.png";
    } else if (t.contains('room')) {
      return "assets/images/room.png";
    } else if (t.contains('service')) {
      return "assets/images/tax_services.png";
    } else if (t.contains('food') || t.contains('beverage') || t.contains('breakfast')) {
      return "assets/images/foodbeverage.png";
    } else {
      return "assets/images/tax_addon.png";
    }
  }

  Widget _buildCategory({
    required int index,
    required String image,
    required String title,
    required String subtitle,
    required List<String> items,
  }) {
    if (index >= _expanded.length) {
      _expanded = List<bool>.from(_expanded)..add(false);
    }

    final bool hasItems = items.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(left: 12.0, right: 12.0),
      child: Container(
        margin: EdgeInsets.only(bottom:isTablet ? 4.h : 5.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: const Color(0x0D000000),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: hasItems
            ? Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: _expanded[index],
            tilePadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            title: Row(
              children: [
                Container(
                  width: isTablet ? 28.w : 40.w,
                  height: isTablet ? 28.w : 40.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9F4F3),
                    borderRadius: BorderRadius.circular(9999.r),
                  ),
                  child: Center(
                    child: Image.asset(image, width: isTablet ? 12.w : 18.w, // Reduced icon size
                      height: isTablet ? 12.h : 18.h,),
                  ),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: TextStyle(
                              fontSize: isTablet ? 8.sp : 13.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF121319))),
                      SizedBox(height: 4.h),
                      Text(subtitle,
                          style: TextStyle(
                              fontSize: isTablet ? 7.sp : 11.sp,
                              color: const Color(0xFF74777F),
                              fontWeight: FontWeight.w400)),
                    ],
                  ),
                ),
              ],
            ),
            onExpansionChanged: (expanded) {
              setState(() {
                _expanded[index] = expanded;
              });
            },
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Divider(color: Colors.grey.shade300, height: 1),
                    SizedBox(height: 12.h),
                    ...items.asMap().entries.map(
                          (entry) => Padding(
                        padding: EdgeInsets.only(
                          bottom: entry.key < items.length - 1  ? (isTablet ? 6.h : 10.h)
                              : (isTablet ? 8.h : 12.h),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("${entry.key + 1}.",
                                style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    color: const Color(0xFF74777F),
                                    fontWeight: FontWeight.w500)),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Text(entry.value,
                                  style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                      color: const Color(0xFF444444),
                                      fontWeight: FontWeight.w400)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        )
            : Padding(
          padding: EdgeInsets.symmetric(horizontal: isTablet ? 12.w : 16.w,
              vertical: isTablet ? 4.h : 8.h),
          child: Row(
            children: [
              Container(
                width: isTablet ? 28.w : 40.w,
                height: isTablet ? 28.w : 40.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFE9F4F3),
                  borderRadius: BorderRadius.circular(9999.r),
                ),
                child: Center(
                  child: Image.asset(image, width: isTablet ? 12.w : 18.w,
                      height: isTablet ? 12.h : 18.h),
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(
                            fontSize: isTablet ? 8.sp : 13.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF121319))),
                    SizedBox(height: 4.h),
                    Text(subtitle,
                        style: TextStyle(
                            fontSize: isTablet ? 7.sp : 11.sp,
                            color: const Color(0xFF74777F),
                            fontWeight: FontWeight.w400)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoBlock(String label, String value, {bool isStatus = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _labelText(label),
        SizedBox(height: 6.h),
        if (isStatus)
          _statusChip(widget.status == "Active")
        else
          _valueText(value),
      ],
    );
  }

  Widget _labelText(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: isTablet ? 8.sp : 13.sp,
        color: const Color(0xFF4B5563),
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _valueText(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: isTablet ? 8.sp : 12.sp,
        color: Colors.black87,
        fontWeight: FontWeight.w400,
      ),
    );
  }

  Widget _statusChip(bool active) {
    return Container(
      padding: EdgeInsets.symmetric( horizontal: isTablet ? 8.w : 12.w, vertical: isTablet ? 2.h : 4.h),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFF4FFF1) : const Color(0xFFF8EAEA),
        border: active ? Border.all(color: const Color(0xFFD7F2CD)) : null,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(
        active ? "Active" : "Inactive",
        style: TextStyle(
          color: active ? const Color(0xFF1FA155) : const Color(0xFFD11A2A),
          fontSize: isTablet ? 7.sp : 12.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _percentageChip(String percentage) {
    return Container(
      padding: EdgeInsets.symmetric( horizontal: isTablet ? 8.w : 10.w, vertical: isTablet ? 2.h : 4.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFEEABA),
        borderRadius: BorderRadius.circular(4.r),
        border: Border.all(
          color: const Color(0xFFFFDC8A),
        ),
      ),
      child: Text(
        "$percentage",
        style: TextStyle(
          color: const Color(0xFF666666),
          fontSize: isTablet ? 7.sp : 12.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _highlightedDateBlock(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: const Color(0xFF666666),
            fontWeight: FontWeight.w400,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 13.sp,
            color: const Color(0xFF121319),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}