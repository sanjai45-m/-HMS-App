import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../models/addon/addon_model_with_pagination.dart';
import 'dart:convert';
import '../../models/addon/update_addon_model.dart';
import '../../models/tax/tax_model.dart';

import '../../providers/addon/update_addon_provider.dart';
import '../../providers/addon/addon_with_pagination_provider.dart';
import '../../providers/tax/tax_provider_with_pagination.dart';
import '../../widgets/new_label_fields.dart';
import 'add_on_management_screen.dart';

class AddOnUpdateScreen extends StatefulWidget {
  final int addOnId;
  final String name;
  final String category;
  final String price;
  final String description;
  final bool status;
  final int branchId;
  final String taxJson;

  const AddOnUpdateScreen({
    super.key,
    required this.addOnId,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.status,
    required this.branchId,
    required this.taxJson,
  });

  @override
  State<AddOnUpdateScreen> createState() => _AddOnUpdateScreenState();
}

class _AddOnUpdateScreenState extends State<AddOnUpdateScreen> {
  late TextEditingController _nameController;
  late TextEditingController _categoryController;
  late TextEditingController _priceController;
  late TextEditingController _descController;

  bool _isFreeService = false;
  bool _isActive = true;

  List<AddOnTax> _selectedTaxes = [];
  List<int> _selectedTaxIds = [];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _categoryController = TextEditingController(text: widget.category);
    _priceController = TextEditingController(text: widget.price);
    _descController = TextEditingController(text: widget.description);
    _isActive = widget.status;

    // Determine if it's a free service based on initial price
    _isFreeService =
        widget.price == "0" ||
            widget.price == "0.0" ||
            double.tryParse(widget.price) == 0.0;

    if (widget.taxJson.isNotEmpty && widget.taxJson != "null") {
      try {
        final List<dynamic> decodedTaxes = jsonDecode(widget.taxJson);
        _selectedTaxes = decodedTaxes
            .map((taxJson) => AddOnTax.fromJson(taxJson as Map<String, dynamic>))
            .toList();
        _selectedTaxIds = _selectedTaxes.map((tax) => tax.taxId).toList();
      } catch (e) {
        _selectedTaxes = [];
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _priceController.dispose();
    _descController.dispose();
    super.dispose();
  }
  void _openTaxSheet() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final Set<int> tempSelectedIds = _selectedTaxIds.toSet();
    final Set<AddOnTax> tempSelectedTaxes = _selectedTaxes.toSet();
    final _searchController = TextEditingController();

    showMaterialModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      expand: false,
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
            ),
            child: Consumer<TaxProvider>(
              builder: (context, taxProvider, child) {
                final taxes = taxProvider.activeTaxes;
                List<TaxModel> filteredTaxes = List.from(taxes);
                final isLoading = taxProvider.isLoading;
                if (taxes.isEmpty && !isLoading) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    taxProvider.fetchTaxes(context: context);
                  });
                }

                return StatefulBuilder(
                  builder: (context, setSheetState) {
                    void filterTaxes(String query) {
                      setSheetState(() {
                        if (query.isEmpty) {
                          filteredTaxes = List.from(taxes);
                        } else {
                          filteredTaxes = taxes
                              .where(
                                (tax) => tax.taxName.toLowerCase().contains(
                              query.toLowerCase(),
                            ),
                          )
                              .toList();
                        }
                      });
                    }

                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.of(context).viewInsets.bottom,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            margin: EdgeInsets.symmetric(vertical: 10.h),
                            width: 45.w,
                            height: 5.h,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(3.r),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 6.h,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Select Applicable Taxes",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    color: const Color(0xFF2D2D2D),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => Navigator.pop(context),
                                  child: const Icon(Icons.close, size: 20),
                                ),
                              ],
                            ),
                          ),
                          Divider(height: 1.h, color: Colors.grey.shade200),
                          Padding(
                            padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 6.h),
                            child: Row(
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    height: isTablet ? 29.h : 34.h,
                                    child: TextField(
                                      controller: _searchController,
                                      onChanged: filterTaxes,
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'Search for taxes...',
                                        hintStyle: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          color: Colors.grey.shade500,
                                        ),
                                        prefixIcon: Icon(
                                          Icons.search,
                                          size: isTablet ? 15.w : 18.w,
                                          color: Colors.grey.shade600,
                                        ),
                                        contentPadding: EdgeInsets.symmetric(
                                          vertical: isTablet ? 8.h : 0.h,
                                          horizontal: 12.w,
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            6.r,
                                          ),
                                          borderSide: BorderSide(
                                            color: Colors.grey.shade300,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            6.r,
                                          ),
                                          borderSide: BorderSide(
                                            color: Colors.grey.shade300,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            6.r,
                                          ),
                                          borderSide: const BorderSide(
                                            color: Color(0xFF75985E),
                                            width: 1.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 10.w),
                                GestureDetector(
                                  onTap: () => setSheetState(() {
                                    bool allSelected =
                                        tempSelectedIds.length == taxes.length;
                                    if (allSelected) {
                                      tempSelectedIds.clear();
                                      tempSelectedTaxes.clear();
                                    } else {
                                      tempSelectedIds.addAll(
                                        taxes.map((tax) => tax.taxId),
                                      );
                                      tempSelectedTaxes.addAll(
                                        taxes.map(
                                              (tax) => AddOnTax(
                                            taxId: tax.taxId,
                                            taxName: tax.taxName,
                                            taxPercentage: tax.percentage,
                                          ),
                                        ),
                                      );
                                    }
                                  }),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: isTablet ? 10.w : 12.w,
                                      vertical: isTablet ? 6.h : 8.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                      tempSelectedIds.length == taxes.length
                                          ? const Color(0xFF75985E)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(5.r),
                                      border: Border.all(
                                        color:
                                        tempSelectedIds.length ==
                                            taxes.length
                                            ? const Color(0xFF75985E)
                                            : Colors.black,
                                      ),
                                    ),
                                    child: Text(
                                      "Select All",
                                      style: TextStyle(
                                        fontSize: isTablet ? 7.sp : 12.sp,
                                        fontWeight: FontWeight.w600,
                                        color:
                                        tempSelectedIds.length ==
                                            taxes.length
                                            ? Colors.white
                                            : Colors.black,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isLoading)
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              child: CircularProgressIndicator(
                                color: const Color(0xFF75985E),
                                strokeWidth: 2.w,
                              ),
                            )
                          else if (filteredTaxes.isEmpty)
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 20.h),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.receipt_long_outlined,
                                    size: isTablet ? 35.w : 40.w,
                                    color: Colors.grey.shade400,
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    'No taxes available',
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Add taxes in tax management first',
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 11.sp,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            ConstrainedBox(
                              constraints: BoxConstraints(maxHeight: 300.h),
                              child: ListView.separated(
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,
                                physics: const ClampingScrollPhysics(),
                                itemCount: filteredTaxes.length,
                                separatorBuilder: (_, __) => Divider(
                                  height: 1,
                                  color: Colors.grey.shade200,
                                ),
                                itemBuilder: (context, index) {
                                  final tax = filteredTaxes[index];
                                  final isSelected = tempSelectedIds.contains(
                                    tax.taxId,
                                  );

                                  return InkWell(
                                    onTap: () {
                                      setSheetState(() {
                                        if (isSelected) {
                                          tempSelectedIds.remove(tax.taxId);
                                          tempSelectedTaxes.removeWhere(
                                                (t) => t.taxId == tax.taxId,
                                          );
                                        } else {
                                          tempSelectedIds.add(tax.taxId);
                                          tempSelectedTaxes.add(
                                            AddOnTax(
                                              taxId: tax.taxId,
                                              taxName: tax.taxName,
                                              taxPercentage: tax.percentage,
                                            ),
                                          );
                                        }
                                      });
                                    },
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16.w,
                                        vertical: 10.h,
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: isTablet ? 14.w : 20.w,
                                            height: isTablet ? 14.h : 20.h,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                              BorderRadius.circular(4.r),
                                              border: Border.all(
                                                color: isSelected
                                                    ? const Color(0xFF75985E)
                                                    : const Color(0xFFCBD5E1),
                                                width: 1.4,
                                              ),
                                              color: isSelected
                                                  ? const Color(0xFF75985E)
                                                  : Colors.white,
                                            ),
                                            child: isSelected
                                                ? Icon(
                                              Icons.check,
                                              size: isTablet ? 16 : 14,
                                              color: Colors.white,
                                            )
                                                : null,
                                          ),
                                          SizedBox(width: 12.w),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  tax.taxName,
                                                  style: TextStyle(
                                                    fontSize: isTablet
                                                        ? 8.sp
                                                        : 12.sp,
                                                    color: const Color(
                                                      0xFF2D2D2D,
                                                    ),
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                                SizedBox(height: 2.h),
                                                Text(
                                                  "${tax.percentage.toStringAsFixed(1)}%",
                                                  style: TextStyle(
                                                    fontSize: isTablet
                                                        ? 7.sp
                                                        : 11.sp,
                                                    color: const Color(
                                                      0xFF667085,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          Divider(height: 1.h, color: Colors.grey.shade200),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 12.h,
                            ),
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedTaxIds = tempSelectedIds.toList();
                                  _selectedTaxes = tempSelectedTaxes.toList();
                                });
                                Navigator.pop(context);
                              },
                              child: Container(
                                height: isTablet ? 35.h : 40.h,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF75985E),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  "Done",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }
  String _prepareTaxJson() {
    if (_selectedTaxes.isEmpty) {
      return '[]';
    }

    final taxIds = _selectedTaxes.map((tax) => tax.taxId).toList();
    return jsonEncode(taxIds);
  }
  Future<void> _updateAddOn(BuildContext context) async {
    FocusScope.of(context).unfocus();

    final provider = Provider.of<UpdateAddOnProvider>(context, listen: false);

    // Validate required fields
    if (_nameController.text.trim().isEmpty) {
      _showErrorDialog('Please enter add-on name');
      return;
    }

    if (_priceController.text.trim().isEmpty && !_isFreeService) {
      _showErrorDialog('Please enter price or mark as free');
      return;
    }
    String taxJson = "";
    if (_selectedTaxes.isNotEmpty) {
      taxJson = _prepareTaxJson();
    }
    else{
      taxJson = "[]";
    }

    // Prepare the update model
    final updateAddOn = UpdateAddOnModel(
      addOnId: widget.addOnId,
      addOnName: _nameController.text.trim(),
      description: _descController.text.trim(),
      isThisFree: _isFreeService,
      price: _isFreeService
          ? 0.0
          : double.tryParse(_priceController.text.trim()) ?? 0.0,
      branchId: widget.branchId,
      taxJson:taxJson ,
      status: _isActive,
    );

    final success = await provider.updateAddOn(updateAddOn);

    if (success && mounted) {
      ToastService.showSuccess(context, "Add-on updated successfully!");

      final addonProvider = Provider.of<AddonWithPaginationProvider>(
        context,
        listen: false,
      );
      await addonProvider.fetchAddOns(context: context);

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const AddOnManagementScreen()),
            (Route<dynamic> route) => route.isFirst,
      );
    } else if (mounted) {
      _showErrorDialog(provider.errorMessage ?? 'Failed to update add-on');
    }
  }

  void _showErrorDialog(String message) {
    if (!mounted) return;
    ToastService.showError(context, message);
  }

  @override
  Widget build(BuildContext context) {
    const double fieldGap = 10.0;

    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final bool isTablet = sizingInfo.isTablet;

        return ChangeNotifierProvider(
          create: (context) => UpdateAddOnProvider(),
          child: Consumer<UpdateAddOnProvider>(
            builder: (context, provider, child) {
              return Scaffold(
                backgroundColor: const Color(0xFFF4F5F4),
                resizeToAvoidBottomInset: true,

                // ───────────── HEADER ─────────────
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
                            "Update Add-On",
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

                // ───────────── BODY ─────────────
                body: Stack(
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: () => FocusScope.of(context).unfocus(),
                      child: SingleChildScrollView(
                        keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: EdgeInsets.symmetric(
                          horizontal: 18.w,
                          vertical: 18.h,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Define an optional add-on that guests can choose during booking or stay.",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 14.sp,
                                color: const Color(0xFF4A4A4A),
                                height: 1.4,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 18.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  buildLabelFieldWithIcon(
                                    label: "Add-On Name",
                                    hint: "--Enter Add-On Name",
                                    controller: _nameController,
                                    iconPath: 'assets/images/tax_addon.png',
                                    isRequired: true,
                                  ),
                                  SizedBox(height: fieldGap.h),


                                  _buildToggleFieldRow(
                                    leadingIcon: 'assets/images/status.png',
                                    label: "Is this a Free Service?",
                                    value: _isFreeService,
                                    onChanged: (v) {
                                      setState(() {
                                        _isFreeService = v;
                                        if (v) {
                                          _priceController.clear();
                                        }
                                      });
                                    },
                                    isTablet: isTablet,
                                  ),
                                  SizedBox(height: fieldGap.h),
                                  if (!_isFreeService)
                                    buildLabelFieldWithIcon(
                                      label: "Base Rate",
                                      hint: "--Enter Price--",
                                      controller: _priceController,
                                      keyboardType: TextInputType.number,
                                      iconPath: 'assets/images/base_rate.png',
                                      isRequired: !_isFreeService,
                                      enabled: !_isFreeService,
                                    ),
                                  if (!_isFreeService)
                                    SizedBox(height: fieldGap.h),
                                  buildCommonDescriptionField(
                                    controller: _descController,
                                    label: "Description",
                                    hint:
                                    "Eg: Includes an additional foldable bed setup with linens.",
                                    isRequired: false,
                                  ),
                                  SizedBox(height: fieldGap.h),
                                  _buildToggleFieldRow(
                                    leadingIcon: 'assets/images/status.png',
                                    label:
                                    "Add-On Status ${_isActive ? '(Active)' : '(Inactive)'}",
                                    value: _isActive,
                                    onChanged: (v) {
                                      setState(() {
                                        _isActive = v;
                                      });
                                    },
                                    statusStyle: true,
                                    isTablet: isTablet,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 14.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Applicable Taxes",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF2D2D2D),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap:_isFreeService == true ? null : _openTaxSheet,
                                        child: Container(
                                          width: isTablet ? 18.w : 26.w,
                                          height: isTablet ? 18.h : 26.h,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFD43C3C),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            Icons.add,
                                            size: isTablet ? 12 : 16,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 8.h),
                                  _selectedTaxes.isEmpty
                                      ? Text(
                                    "No taxes have been applied",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: const Color(0xFF6B6B6B),
                                    ),
                                  )
                                      : Wrap(
                                    spacing: 10.w,
                                    runSpacing: 8.h,
                                    children: _selectedTaxes.map((tax) {
                                      return Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: isTablet ? 8.w : 10.w,
                                          vertical: isTablet ? 4.h : 6.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEAF8FA),
                                          borderRadius: BorderRadius.circular(
                                            isTablet ? 6.r : 8.r,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              tax.taxName,
                                              style: TextStyle(
                                                fontSize: isTablet ? 7.sp : 12.sp,
                                                color: const Color(0xFF2D2D2D),
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            SizedBox(width: isTablet ? 4.w : 6.w),
                                            GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  _selectedTaxIds.remove(
                                                    tax.taxId,
                                                  );
                                                  _selectedTaxes.remove(tax);
                                                });
                                              },
                                              child: CircleAvatar(
                                                radius: isTablet ? 7.r : 10.r,
                                                backgroundColor: Color(
                                                  0xFF4B8C96,
                                                ),
                                                child: Icon(
                                                  Icons.close,
                                                  size: isTablet ? 10 : 16,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 100.h),
                          ],
                        ),
                      ),
                    ),
                    if (provider.isLoading)
                      Container(
                        color: Colors.black.withOpacity(0.5),
                        child: Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

                bottomNavigationBar: Container(
                  padding: EdgeInsets.zero,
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
                      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
                      child: GestureDetector(
                        onTap: provider.isLoading
                            ? null
                            : () => _updateAddOn(context),
                        child: Container(
                          height: isTablet ? 30.h : 35.h,
                          decoration: BoxDecoration(
                            color: provider.isLoading
                                ? Colors.grey
                                : const Color(0xFF75985E),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          alignment: Alignment.center,
                          child: provider.isLoading
                              ? SizedBox(
                            height: 20.h,
                            width: 20.h,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                              : Text(
                            "Update Add-On",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: isTablet ? 8.sp : 13.sp,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildToggleFieldRow({
    required String leadingIcon,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool statusStyle = false,
    required bool isTablet,
  }) {
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(6.r)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Image.asset(
                leadingIcon,
                height: isTablet ? 17.h : 20.h,
                width: isTablet ? 17.w : 20.w,
                fit: BoxFit.contain,
              ),
              SizedBox(width: 10.w),
              statusStyle
                  ? RichText(
                text: TextSpan(
                  text: 'Add-On Status ',
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.5.sp,
                    color: const Color(0xFF2D2D2D),
                    fontWeight: FontWeight.w500,
                    height: 1.2,
                  ),
                  children: [
                    TextSpan(
                      text: value ? '(Active)' : '(Inactive)',
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 12.sp,
                        fontWeight: FontWeight.w500,
                        color: value
                            ? const Color(0xFF0CB417)
                            : const Color(0xFFF82929),
                      ),
                    ),
                  ],
                ),
              )
                  : Text(
                label,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.5.sp,
                  color: const Color(0xFF2D2D2D),
                  fontWeight: FontWeight.w500,
                  height: 1.2,
                ),
              ),
            ],
          ),
          Transform.scale(
            scale: 0.9,
            child: Switch(
              value: value,
              activeColor: Colors.white,
              activeTrackColor: const Color.fromARGB(255, 14, 105, 240),
              inactiveThumbColor: const Color.fromARGB(255, 173, 163, 163),
              inactiveTrackColor: const Color(0xFFE0E0E0),
              trackOutlineColor: MaterialStateProperty.all(Colors.transparent),
              splashRadius: 0,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
