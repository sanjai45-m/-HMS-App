import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/service/service_management_screen.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../models/addon/addon_model_with_pagination.dart';
import '../../models/service/create_service_model.dart';
import '../../models/service_category/service_category_model_response.dart';
import '../../models/tax/tax_model.dart';
import '../../providers/service/create_service_provider.dart';
import '../../providers/service/service_listing_provider.dart';
import '../../providers/service_category/service_category_provider.dart';
import '../../providers/tax/tax_provider_with_pagination.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import '../../widgets/new_label_fields.dart';

class NewServiceScreen extends StatefulWidget {
  const NewServiceScreen({super.key});

  @override
  State<NewServiceScreen> createState() => _NewServiceScreenState();
}

class _NewServiceScreenState extends State<NewServiceScreen> {
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _rateController = TextEditingController();
  final _descController = TextEditingController();
  bool _isFreeService = false;
  ServiceCategory? selectedCategory;
  List<AddOnTax> _selectedTaxes = [];
  List<int> _selectedTaxIds = [];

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
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width,
            ),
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
                    final bool isTablet = ScreenUtil().screenWidth > 600;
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
                                  child: Icon(
                                    Icons.close,
                                    size: isTablet ? 20 : 20,
                                  ),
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
                                        hintText: 'Search for taxes...',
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
                                    size: 40.w,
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
                                      fontSize: isTablet ? 8.sp : 11.sp,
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
                                                    size: isTablet ? 14 : 14,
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
                                                        ? 8.sp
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
                                height: isTablet ? 25.h : 30.h,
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchCategories();
    });
  }

  void _fetchCategories() {
    final provider = Provider.of<ServiceCategoryProvider>(
      context,
      listen: false,
    );
    provider.fetchServiceCategories(context: context);
  }

  String _convertTaxesToJson() {
    // final taxIdsList = _selectedTaxIds.map((id) => {'taxId': id}).toList();
    return json.encode(_selectedTaxIds);
  }

  void _clearForm() {
    _nameController.clear();
    _codeController.clear();
    _rateController.clear();
    _descController.clear();
    setState(() {
      _isFreeService = false;
      selectedCategory = null;
      _selectedTaxes.clear();
      _selectedTaxIds.clear();
    });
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
        final bool isTablet = ScreenUtil().screenWidth > 600;
        return Scaffold(
          backgroundColor: const Color(0xFFF4F5F4),
          appBar: GradientAppBar(title: "Add New Service"),
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Define an optional service that guests can choose during booking or stay.",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF4A4A4A),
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
                          label: "Base Rate",
                          hint: "--Enter Price--",
                          controller: _rateController,
                          enabled: !_isFreeService,
                          keyboardType: TextInputType.number,
                          iconPath: 'assets/images/base_rate.png',
                          isRequired: !_isFreeService,
                        ),
                        buildLabelFieldWithIcon(
                          label: "Service Code",
                          hint: "--Enter Service Code--",
                          controller: _codeController,
                          iconPath: 'assets/images/categorycode.png',
                          isRequired: false,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  'assets/images/freeservice.png',
                                  height: isTablet ? 16.h : 20.h,
                                  width: isTablet ? 16.w : 20.w,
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
                                onChanged: (v) =>
                                    setState(() => _isFreeService = v),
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
                                  height: isTablet ? 16.h : 20.h,
                                  width: isTablet ? 16.w : 20.w,
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: _buildCategoryDropdown(provider),
                                ),
                              ],
                            );
                          },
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
                                  fontSize: isTablet ? 8.sp : 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF2D2D2D),
                                ),
                              ),
                              GestureDetector(
                                onTap: _isFreeService == true
                                    ? null
                                    : _openTaxSheet,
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
                                              color: Color(0xFF5CA7A0),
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
          bottomNavigationBar: _buildSaveBar(context),
        );
      },
    );
  }

  Widget _buildCategoryDropdown(ServiceCategoryProvider provider) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    if (provider.errorMessage != null) {
      return Text(
        'Error: ${provider.errorMessage}',
        style: TextStyle(color: Colors.red, fontSize: isTablet ? 8.sp : 12.sp),
      );
    }

    final categories = provider.serviceCategories
        .where((service) => service.status == true)
        .toList();
    if (categories != null && !categories.contains(selectedCategory)) {
      selectedCategory = null;
    }
    return buildHyphenNewDropdown<ServiceCategory>(
      label: "Category",
      isRequired: true,
      hint: categories.isEmpty ? "No categories available" : "Select Category",
      value: selectedCategory,
      items: categories,
      onChanged: (val) {
        setState(() => selectedCategory = val);
      },
      getItemLabel: (category) => category.serviceCategoryName,
    );
  }

  Widget _buildSaveBar(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Consumer<CreateServiceProvider>(
      builder: (context, createServiceProvider, child) {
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
                  if (!_isFreeService && _rateController.text.trim().isEmpty) {
                    ToastService.showError(
                      context,
                      "Please enter service rate",
                    );
                    return;
                  }
                  final service = CreateServiceModel(
                    serviceCategoryId: selectedCategory!.serviceCategoryId,
                    serviceName: _nameController.text.trim(),
                    description: _descController.text.trim(),
                    code: _codeController.text.trim(),
                    isFreeService: _isFreeService,
                    serviceCost: _isFreeService
                        ? 0.0
                        : double.tryParse(_rateController.text.trim()) ?? 0.0,
                    taxJson: _convertTaxesToJson(),
                  );

                  final success = await createServiceProvider.createService(
                    service,
                  );

                  if (success) {
                    ToastService.showSuccess(
                      context,
                      'Service created successfully',
                    );
                    final itemListProvider =
                        Provider.of<ServiceListingProvider>(
                          context,
                          listen: false,
                        );
                    await itemListProvider.fetchServices(context: context);
                    _clearForm();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ServiceManagementScreen(),
                      ),
                    );
                  } else {
                    ToastService.showError(context, "Failed to create service");
                  }
                },
                child: Container(
                  height: isTablet ? 30.h : 38.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF75985E),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  alignment: Alignment.center,
                  child: createServiceProvider.isLoading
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
                          "Save Service",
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
