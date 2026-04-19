import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/service/service_management_screen.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/helpers.dart';
import '../../models/addon/addon_model_with_pagination.dart';
import '../../models/service/update_service_model.dart';
import '../../models/service_category/service_category_model_response.dart';
import '../../models/tax/tax_model.dart';
import '../../providers/service/service_listing_provider.dart';
import '../../providers/service/update_service_provider.dart';
import '../../providers/service_category/service_category_provider.dart';
import '../../providers/tax/tax_provider_with_pagination.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import '../../widgets/new_label_fields.dart';

class UpdateServiceScreen extends StatefulWidget {
  final Map<String, dynamic>? serviceData;

  const UpdateServiceScreen({super.key, this.serviceData});

  @override
  State<UpdateServiceScreen> createState() => _UpdateServiceScreenState();
}

class _UpdateServiceScreenState extends State<UpdateServiceScreen> {
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _rateController = TextEditingController();
  final _descController = TextEditingController();
  bool _isFreeService = false;
  bool _status = true;
  ServiceCategory? selectedCategory;

  bool get isTablet => ScreenUtil().screenWidth > 600;
  List<AddOnTax> _selectedTaxes = [];
  List<int> _selectedTaxIds = [];

  @override
  void initState() {
    super.initState();
    _prefillData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchCategories();
      _ensureTaxesLoaded();
    });
  }

  void _ensureTaxesLoaded() async {
    final taxProvider = Provider.of<TaxProvider>(context, listen: false);
    if (taxProvider.activeTaxes.isEmpty) {
      await taxProvider.fetchTaxes(context: context);
      if (_selectedTaxIds.isNotEmpty && _selectedTaxes.isEmpty) {
        _fetchTaxDetails();
      }
    }
  }

  void _prefillData() {
    if (widget.serviceData != null) {
      final data = widget.serviceData!;
      _nameController.text = data['serviceName'] ?? '';
      _codeController.text = data['code'] ?? '';
      _descController.text = data['description'] ?? '';
      _isFreeService = data['isFreeService'] ?? false;
      _status = data['status'] ?? true;
      if (!_isFreeService && data['serviceCost'] != null) {
        _rateController.text = data['serviceCost'].toString();
      }
      _selectedTaxIds.clear();
      _selectedTaxes.clear();
      if (data['taxJson'] != null) {
        try {
          final taxJson = json.decode(data['taxJson']);
          if (taxJson is List) {
            _selectedTaxIds = List<int>.from(taxJson);
          }
        } catch (e) {
          print('Error parsing tax JSON: $e');
        }
      } else if (data['taxList'] != null && data['taxList'] is List) {
        final taxList = data['taxList'] as List;
        for (var taxData in taxList) {
          if (taxData is TaxModel) {
            _selectedTaxIds.add(taxData.taxId);
            _selectedTaxes.add(
              AddOnTax(
                taxId: taxData.taxId,
                taxName: taxData.taxName,
                taxPercentage: taxData.percentage,
              ),
            );
          }
        }
      }
      if (_selectedTaxIds.isNotEmpty && _selectedTaxes.isEmpty) {
        _fetchTaxDetails();
      }
    }
  }

  void _fetchTaxDetails() async {
    try {
      final taxProvider = Provider.of<TaxProvider>(context, listen: false);
      await taxProvider.fetchTaxes(context: context);

      final allTaxes = taxProvider.activeTaxes;

      for (int taxId in _selectedTaxIds) {
        final tax = allTaxes.firstWhere(
          (t) => t.taxId == taxId,
          orElse: () => TaxModel(
            taxId: taxId,
            taxName: 'Unknown Tax',
            percentage: 0.0,
            status: false,
            branchId: 0,
            branchName: '',
            createdDate: '',
            mappedTaxes: [],
          ),
        );
        if (!_selectedTaxes.any((t) => t.taxId == taxId)) {
          _selectedTaxes.add(
            AddOnTax(
              taxId: tax.taxId,
              taxName: tax.taxName,
              taxPercentage: tax.percentage,
            ),
          );
        }
      }

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      print('Error fetching tax details: $e');
    }
  }

  void _openTaxSheet() {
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
                            padding: isTablet
                                ? EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 4.h,
                                  )
                                : EdgeInsets.symmetric(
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
                                  child: Icon(Icons.close, size: 20),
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
                                    height: isTablet ? 28.h : 34.h,
                                    child: TextField(
                                      controller: _searchController,
                                      onChanged: filterTaxes,
                                      decoration: InputDecoration(
                                        hintText: 'Search for taxes',
                                        hintStyle: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          color: Colors.grey.shade500,
                                        ),
                                        prefixIcon: Icon(
                                          Icons.search,
                                          size: isTablet ? 12.w : 18.w,
                                          color: Colors.grey.shade600,
                                        ),
                                        contentPadding: EdgeInsets.symmetric(
                                          vertical: 8.h,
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
                                    padding: isTablet
                                        ? EdgeInsets.symmetric(
                                            horizontal: 10.w,
                                            vertical: 6.h,
                                          )
                                        : EdgeInsets.symmetric(
                                            horizontal: 12.w,
                                            vertical: 8.h,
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
                                    size: isTablet ? 30.w : 40.w,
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
                                      padding: isTablet
                                          ? EdgeInsets.symmetric(
                                              horizontal: 12.w,
                                              vertical: 8.h,
                                            )
                                          : EdgeInsets.symmetric(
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
                                                    size: 14,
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
                                height: isTablet ? 30.h : 40.h,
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

  void _fetchCategories() {
    final provider = Provider.of<ServiceCategoryProvider>(
      context,
      listen: false,
    );
    provider.fetchServiceCategories(context: context);
    if (widget.serviceData != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final categoryId = widget.serviceData!['serviceCategoryId'];
        if (categoryId != null) {
          final categories = provider.serviceCategories;
          if (categories.isEmpty) {
            Future.delayed(const Duration(milliseconds: 500), () {
              final refreshedCategories = provider.serviceCategories;
              if (refreshedCategories.isNotEmpty) {
                final category = refreshedCategories.firstWhere(
                  (cat) => cat.serviceCategoryId == categoryId,
                  orElse: () => refreshedCategories.first,
                );
                if (mounted) {
                  setState(() {
                    selectedCategory = category;
                  });
                }
              }
            });
          } else {
            final category = categories.firstWhere(
              (cat) => cat.serviceCategoryId == categoryId,
              orElse: () => categories.first,
            );
            if (mounted) {
              setState(() {
                selectedCategory = category;
              });
            }
          }
        }
      });
    }
  }

  String _convertTaxesToJson() {
    return json.encode(_selectedTaxIds);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _rateController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const double fieldGap = 10.0;

    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        return Scaffold(
          backgroundColor: const Color(0xFFF4F5F4),
          appBar: GradientAppBar(title: "Update Service"),
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Update the service details below.",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      color: const Color(0xFF4A4A4A),
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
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
                          label: "Service Name",
                          hint: "--Enter Service Name--",
                          controller: _nameController,
                          iconPath: 'assets/images/addon_name.png',
                          isRequired: true,
                        ),
                        buildLabelFieldWithIcon(
                          label: "Service Code",
                          hint: "--Enter Service Code--",
                          controller: _codeController,
                          iconPath: 'assets/images/categorycode.png',
                          isRequired: false,
                        ),
                        buildLabelFieldWithIcon(
                          label: "Base Rate",
                          hint: "--Enter Price--",
                          controller: _rateController,
                          enabled: !_isFreeService,
                          keyboardType: TextInputType.number,
                          iconPath: 'assets/images/base_rate.png',
                          isRequired: !_isFreeService,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  'assets/images/freeservice.png',
                                  height: isTablet ? 15.h : 20.h,
                                  width: isTablet ? 15.w : 20.w,
                                ),
                                SizedBox(width: 10.w),
                                Text(
                                  "Is this a Free Service?",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 13.5.sp,
                                    color: const Color(0xFF2D2D2D),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            Transform.scale(
                              scale: 0.8,
                              child: Switch(
                                value: _isFreeService,
                                activeColor: Colors.white,
                                activeTrackColor: const Color(0xFF75985E),
                                inactiveThumbColor: Colors.white,
                                inactiveTrackColor: const Color(0xFFE0E0E0),
                                trackOutlineColor: WidgetStateProperty.all(
                                  Colors.transparent,
                                ),
                                onChanged: (v) => setState(() {
                                  _isFreeService = v;
                                  _rateController.text = '';
                                  _selectedTaxes = [];
                                  _selectedTaxIds = [];
                                }),
                              ),
                            ),
                          ],
                        ),
                        Consumer<ServiceCategoryProvider>(
                          builder: (context, provider, child) {
                            return Row(
                              children: [
                                Image.asset(
                                  "assets/images/payment_terms.png",
                                  height: isTablet ? 15.h : 20.h,
                                  width: isTablet ? 15.w : 20.w,
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: _buildCategoryDropdown(provider),
                                ),
                              ],
                            );
                          },
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  'assets/images/freeservice.png',
                                  height: isTablet ? 15.h : 20.h,
                                  width: isTablet ? 15.w : 20.w,
                                ),
                                SizedBox(width: 10.w),
                                Text(
                                  "Status",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    color: const Color(0xFF2D2D2D),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(width: 5.w),
                                Text(
                                  _status ? "Active" : "Inactive",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    color: _status
                                        ? const Color(0xFF75985E)
                                        : Colors.red,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            Transform.scale(
                              scale: 0.8,
                              child: Switch(
                                value: _status,
                                activeColor: Colors.white,
                                activeTrackColor: const Color(0xFF75985E),
                                inactiveThumbColor: Colors.white,
                                inactiveTrackColor: const Color(0xFFE0E0E0),
                                trackOutlineColor: WidgetStateProperty.all(
                                  Colors.transparent,
                                ),
                                onChanged: (v) => setState(() => _status = v),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: fieldGap.h),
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
                  SizedBox(height: 14.h),
                  if (_isFreeService != true)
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
                                  fontSize: isTablet ? 7.sp : 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF2D2D2D),
                                ),
                              ),
                              GestureDetector(
                                onTap: _isFreeService == false
                                    ? _openTaxSheet
                                    : null,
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
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    color: const Color(0xFF6B6B6B),
                                  ),
                                )
                              : Wrap(
                                  spacing: 10.w,
                                  runSpacing: 8.h,
                                  children: _selectedTaxes.map((tax) {
                                    return Container(
                                      padding: isTablet
                                          ? EdgeInsets.symmetric(
                                              horizontal: 8.w,
                                              vertical: 4.h,
                                            )
                                          : EdgeInsets.symmetric(
                                              horizontal: 10.w,
                                              vertical: 6.h,
                                            ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEAF8FA),
                                        borderRadius: BorderRadius.circular(
                                          16.r,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            tax.taxName,
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 13.sp,
                                              color: const Color(0xFF2D2D2D),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          SizedBox(width: 6.w),
                                          GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                _selectedTaxIds.remove(
                                                  tax.taxId,
                                                );
                                                _selectedTaxes.removeWhere(
                                                  (t) => t.taxId == tax.taxId,
                                                );
                                              });
                                            },
                                            child: Icon(
                                              Icons.close,
                                              size: isTablet ? 12 : 16,
                                              color: const Color(0xFF5CA7A0),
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
          bottomNavigationBar: _buildUpdateBar(context),
        );
      },
    );
  }

  Widget _buildCategoryDropdown(ServiceCategoryProvider provider) {
    if (provider.errorMessage != null) {
      return Text(
        'Error: ${provider.errorMessage}',
        style: TextStyle(color: Colors.red, fontSize: isTablet ? 8.sp : 12.sp),
      );
    }

    final categories = provider.serviceCategories
        .where((service) => service.status == true)
        .toList();

    ServiceCategory? validSelectedCategory;

    if (selectedCategory != null && categories.isNotEmpty) {
      try {
        validSelectedCategory = categories.firstWhere(
          (cat) => cat.serviceCategoryId == selectedCategory!.serviceCategoryId,
        );
      } catch (e) {
        validSelectedCategory = null;
      }
    }

    if (validSelectedCategory != null &&
        selectedCategory != validSelectedCategory) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            selectedCategory = validSelectedCategory;
          });
        }
      });
    }

    return buildHyphenNewDropdown<ServiceCategory>(
      label: "Category",
      isRequired: true,
      hint: categories.isEmpty ? "No categories available" : "Select Category",
      value: validSelectedCategory,
      items: categories,
      onChanged: categories.isEmpty
          ? null
          : (val) {
              setState(() {
                selectedCategory = val;
              });
            },
      getItemLabel: (category) => category.serviceCategoryName,
    );
  }

  Widget _buildUpdateBar(BuildContext context) {
    return Consumer<UpdateServiceProvider>(
      builder: (context, updateServiceProvider, child) {
        return Container(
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
                onTap: () async {
                  if (_nameController.text.trim().isEmpty) {
                    ToastService.showError(
                      context,
                      "Please enter service name",
                    );
                    return;
                  }
                  if (selectedCategory == null) {
                    ToastService.showError(context, "Please select a category");
                    return;
                  }

                  final service = UpdateServiceModel(
                    serviceId: widget.serviceData?['serviceId'] ?? 0,
                    serviceCategoryId: selectedCategory!.serviceCategoryId,
                    serviceName: _nameController.text.trim(),
                    description: _descController.text.trim(),
                    code: _codeController.text.trim(),
                    isFreeService: _isFreeService,
                    status: _status,
                    serviceCost: _isFreeService
                        ? 0.0
                        : double.tryParse(_rateController.text.trim()) ?? 0.0,
                    taxJson: _convertTaxesToJson(),
                  );
                  final success = await updateServiceProvider.updateService(
                    service,
                  );

                  if (success) {
                    ToastService.showSuccess(
                      context,
                      updateServiceProvider.successMessage ??
                          "Service updated successfully",
                    );

                    final serviceListingProvider =
                        Provider.of<ServiceListingProvider>(
                          context,
                          listen: false,
                        );
                    await serviceListingProvider.fetchServices(
                      context: context,
                    );

                    if (mounted) {
                      Navigator.popUntil(context, (route) => route.isFirst);
                      pushFast(context, ServiceManagementScreen(), ms: 100);
                    }
                  } else {
                    ToastService.showError(
                      context,
                      updateServiceProvider.errorMessage ??
                          "Failed to update service",
                    );
                  }
                },
                child: Container(
                  height: isTablet ? 30.h : 35.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF75985E),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  alignment: Alignment.center,
                  child: updateServiceProvider.isLoading
                      ? SizedBox(
                          width: 20.w,
                          height: 20.h,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.w,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Text(
                          "Update Service",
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
        );
      },
    );
  }
}
