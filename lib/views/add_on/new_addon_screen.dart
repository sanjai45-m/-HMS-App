import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:provider/provider.dart';
import '../../core/services/toaster_message/toast_service.dart';
import '../../models/addon/create_addon_model.dart';
import '../../models/tax/tax_model.dart';
import '../../providers/addon/addon_with_pagination_provider.dart';
import '../../providers/addon/create_addon_provider.dart';
import '../../providers/branch/selected_branch_provider.dart';
import '../../providers/tax/tax_provider_with_pagination.dart';
import '../../widgets/new_label_fields.dart';

class NewAddOnScreen extends StatefulWidget {
  const NewAddOnScreen({super.key});

  @override
  State<NewAddOnScreen> createState() => _NewAddOnScreenState();
}

class _NewAddOnScreenState extends State<NewAddOnScreen> {
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _rateController = TextEditingController();
  final _descController = TextEditingController();
  bool _isFreeService = false;

  List<AddOnTax> _selectedTaxes = [];
  List<int> _selectedTaxIds = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeTaxes();
    });
  }

  void _initializeTaxes() {
    final taxProvider = context.read<TaxProvider>();
    taxProvider.fetchTaxes(context: context);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _rateController.dispose();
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

  bool _validateForm() {
    if (_nameController.text.trim().isEmpty) {
      ToastService.showError(context, "Please enter Add-On Name");
      return false;
    }

    if (!_isFreeService && _rateController.text.trim().isEmpty) {
      ToastService.showError(context, "Please enter Base Rate for paid service");
      return false;
    }

    return true;
  }

  String _prepareTaxJson() {
    final taxIds = _selectedTaxes.map((tax) => tax.taxId).toList();
    return jsonEncode(taxIds);
  }

  Future<void> _submitForm() async {
    FocusScope.of(context).unfocus();

    if (!_validateForm()) {
      return;
    }

    final provider = context.read<CreateAddOnProvider>();
    final branchProvider = context.read<SelectedBranchProvider>();
    final addOnPaginationProvider = context.read<AddonWithPaginationProvider>();

    provider.clearMessages();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF75985E)),
        ),
      ),
    );

    try {
      String taxJson = "";
      if (_selectedTaxes.isNotEmpty) {
        taxJson = _prepareTaxJson();
      }

      final success = await provider.createAddOn(
        addOnName: _nameController.text.trim(),
        description: _descController.text.trim(),
        isThisFree: _isFreeService,
        price: _isFreeService ? 0.0 : double.parse(_rateController.text.trim()),
        branchId: int.parse(branchProvider.selectedBranchId!),
        taxJson: taxJson,
      );
      Navigator.pop(context);

      if (success) {
        ToastService.showSuccess(
          context,
          provider.successMessage ?? "Add-On Created Successfully",
        );
        await addOnPaginationProvider.refreshAddOns();

        if (mounted) {
          Navigator.pop(context, true);
        }
      } else if (mounted) {
        final errorMsg = provider.errorMessage ?? "Failed to create add-on";
        ToastService.showError(context, errorMsg);
      }
    } catch (e) {
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
      if (mounted) {
        ToastService.showError(
          context,
          "An error occurred while creating add-on",
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const double fieldGap = 10.0;

    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => TaxProvider())],
      child: Consumer<CreateAddOnProvider>(
        builder: (context, provider, child) {
          final bool isTablet = ScreenUtil().screenWidth > 600;
          return Scaffold(
            backgroundColor: const Color(0xFFF4F5F4),
            resizeToAvoidBottomInset: true,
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
                        "Add New Add-On",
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
            body: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => FocusScope.of(context).unfocus(),
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Define an optional add-on that guests can choose during booking or stay.",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        color: const Color(0xFF383A41),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 8.h),

                    // ───────────── WHITE CARD ─────────────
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
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 🔹 Add-On Name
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
                                  _rateController.clear();
                                }
                              });
                            },
                          ),
                          SizedBox(height: fieldGap.h),
                          buildLabelFieldWithIcon(
                            label: "Base Rate",
                            hint: "--Enter Price--",
                            controller: _rateController,
                            keyboardType: TextInputType.number,
                            iconPath: 'assets/images/base_rate.png',
                            isRequired: !_isFreeService,
                            enabled: !_isFreeService,
                          ),
                          SizedBox(height: fieldGap.h),
                          // 🔹 Description
                          buildCommonDescriptionField(
                            controller: _descController,
                            label: "Description",
                            hint:
                            "Eg: Includes an additional foldable bed setup with linens.",
                            isRequired: false,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: fieldGap.h),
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
                                onTap:_isFreeService==true?null: _openTaxSheet,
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

            // ───────────── SAVE BUTTON ─────────────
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
                    onTap: provider.isLoading ? null : _submitForm,
                    child: Container(
                      height: isTablet ? 33.h : 38.h,
                      decoration: BoxDecoration(
                        color: provider.isLoading
                            ? Colors.grey
                            : const Color(0xFF75985E),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      alignment: Alignment.center,
                      child: provider.isLoading
                          ? SizedBox(
                        width: 20.w,
                        height: 20.h,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                          : Text(
                        "Save Add-On",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: isTablet ? 8.sp : 14.sp,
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
  }

  Widget _buildToggleFieldRow({
    required String leadingIcon,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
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
              Text(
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
