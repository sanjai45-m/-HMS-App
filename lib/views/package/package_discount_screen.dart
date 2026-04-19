import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/views/package/package_management_screen.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../models/package/package_response_model.dart';
import '../../providers/packages/update_discount_provider.dart';

class PackageDiscountScreen extends StatefulWidget {
  final List<PackageModel> packages;
  const PackageDiscountScreen({super.key, required this.packages});

  @override
  State<PackageDiscountScreen> createState() => _PackageDiscountScreenState();
}

class _PackageDiscountScreenState extends State<PackageDiscountScreen> {
  bool _isDynamic = false;
  bool _selectAll = false;
  String _selectedStatus = "All Status";
  String _selectedCategory = "All Category";
  double _globalDiscount = 10.0;

  final TextEditingController _globalController = TextEditingController();
  final Map<int, TextEditingController> _controllers = {};
  String? _selectedOrderBy;
  String? _selectedOrder;

  List<PackageModel> _filteredPackages = [];
  List<String> _availableCategories = [];

  // Local state for discount percentages and selection
  final Map<int, double> _packageDiscounts = {};
  final Map<int, bool> _packageSelections = {};

  @override
  void initState() {
    super.initState();
    _globalController.text = _globalDiscount.toStringAsFixed(0);
    _filteredPackages = List.from(widget.packages);

    // Extract unique categories from packages
    _availableCategories = ["All Category"];
    _availableCategories.addAll(
      widget.packages
          .map((pkg) => pkg.packageCategoryName)
          .where((category) => category.isNotEmpty)
          .toSet()
          .toList(),
    );

    // Initialize local state for discounts and selections
    for (int i = 0; i < widget.packages.length; i++) {
      _packageDiscounts[i] = 0.0;
      _packageSelections[i] = false;
      _controllers[i] = TextEditingController(text: "0");
    }
  }

  @override
  void dispose() {
    _globalController.dispose();
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _filterPackages() {
    setState(() {
      _filteredPackages = widget.packages.where((pkg) {
        final matchStatus =
            _selectedStatus == "All Status" ||
            (_selectedStatus == "Active" && pkg.status) ||
            (_selectedStatus == "Inactive" && !pkg.status);

        final matchCategory =
            _selectedCategory == "All Category" ||
            pkg.packageCategoryName == _selectedCategory;

        return matchStatus && matchCategory;
      }).toList();
    });
  }

  void _showSortBottomSheet(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width,
      ),
      builder: (modalContext) {
        return SafeArea(
          top: false,
          child: Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -55.h,
                child: GestureDetector(
                  onTap: () => Navigator.pop(modalContext),
                  child: Container(
                    width: isTablet ? 32.w : 45.w,
                    height: isTablet ? 32.h : 45.h,
                    decoration: const BoxDecoration(
                      color: Color(0xFF484640),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: isTablet ? 12.sp : 18.sp,
                    ),
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 15.w : 18.w,
                  vertical: isTablet ? 12.h : 15.h,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(14.r),
                  ),
                ),
                child: StatefulBuilder(
                  builder: (context, setModalState) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              'assets/images/sort.png',
                              width: isTablet ? 14.w : 18.w,
                              height: isTablet ? 14.h : 18.h,
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              "Sort By",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => Navigator.pop(modalContext),
                              child: Icon(
                                Icons.close,
                                size: isTablet ? 16.w : 20.w,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20.h),
                        _buildSortOption(
                          setModalState,
                          field: "Package Name",
                          value: "packageName",
                        ),
                        _buildSortOption(
                          setModalState,
                          field: "Price",
                          value: "price",
                        ),
                        _buildSortOption(
                          setModalState,
                          field: "Duration",
                          value: "duration",
                        ),
                        SizedBox(height: 12.h),
                        Divider(height: 1.h, color: Colors.grey.shade300),
                        SizedBox(height: 10.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                _getSelectedSortText(),
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.pop(modalContext);
                                _applySort();
                              },
                              child: Container(
                                width: isTablet ? 60.w : 70.w,
                                height: isTablet ? 26.h : 30.h,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF75985E),
                                  borderRadius: BorderRadius.circular(5.r),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  "Apply",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isTablet ? 7.sp : 12.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getSelectedSortText() {
    if (_selectedOrderBy == null) return "None";
    if (_selectedOrderBy == 'packageName') {
      return _selectedOrder == 'desc'
          ? 'Package Name (Z→A)'
          : 'Package Name (A→Z)';
    } else if (_selectedOrderBy == 'price') {
      return _selectedOrder == 'desc' ? 'Price (High→Low)' : 'Price (Low→High)';
    } else if (_selectedOrderBy == 'duration') {
      return _selectedOrder == 'desc'
          ? 'Duration (Long→Short)'
          : 'Duration (Short→Long)';
    }
    return "None";
  }

  Widget _buildSortOption(
    StateSetter setModalState, {
    required String field,
    required String value,
  }) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final isSelected = _selectedOrderBy == value;
    String orderText = '';
    if (value == 'packageName') {
      orderText = _selectedOrder == 'desc' ? 'Z→A' : 'A→Z';
    } else if (value == 'price') {
      orderText = _selectedOrder == 'desc' ? 'High→Low' : 'Low→High';
    } else if (value == 'duration') {
      orderText = _selectedOrder == 'desc' ? 'Long→Short' : 'Short→Long';
    }

    return GestureDetector(
      onTap: () {
        setModalState(() {
          if (isSelected) {
            _selectedOrder = _selectedOrder == 'asc' ? 'desc' : 'asc';
          } else {
            _selectedOrderBy = value;
            _selectedOrder = 'asc';
          }
        });
      },
      child: Container(
        height: isTablet ? 30.h : 34.h,
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isSelected ? const Color(0xFF75985E) : Colors.transparent,
            width: 1.3,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              field,
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 12.sp,
                color: isSelected ? Colors.black : const Color(0xFF6B6B6B),
              ),
            ),
            if (isSelected)
              Row(
                children: [
                  Text(
                    orderText,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 12.sp,
                      color: const Color(0xFF90929E),
                    ),
                  ),
                  Icon(
                    _selectedOrder == 'desc'
                        ? Icons.arrow_downward_rounded
                        : Icons.arrow_upward_rounded,
                    size: isTablet ? 12.sp : 14.sp,
                    color: const Color(0xFF90929E),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  void _applySort() {
    if (_selectedOrderBy == null) return;
    setState(() {
      final sorted = List<PackageModel>.from(_filteredPackages);
      sorted.sort((a, b) {
        if (_selectedOrderBy == 'packageName') {
          return a.packageName.toLowerCase().compareTo(
            b.packageName.toLowerCase(),
          );
        } else if (_selectedOrderBy == 'price') {
          return a.packagePricePerPerson.compareTo(b.packagePricePerPerson);
        } else {
          return a.numberOfDays.compareTo(b.numberOfDays);
        }
      });
      _filteredPackages = _selectedOrder == 'desc'
          ? sorted.reversed.toList()
          : sorted;
    });
  }

  // In PackageDiscountScreen class

  // Enhanced _applyDiscount method with validation
  void _applyDiscount() async {
    // Create a map of package discounts to send
    final Map<int, double> resultDiscounts = {};

    for (int i = 0; i < widget.packages.length; i++) {
      if (_isDynamic) {
        if (_packageSelections[i] == true) {
          resultDiscounts[widget.packages[i].packageId] = _globalDiscount;
        }
      } else {
        final val = double.tryParse(_controllers[i]!.text.trim()) ?? 0.0;
        resultDiscounts[widget.packages[i].packageId] = val;
      }
    }

    // Validate the discounts
    final updateProvider = Provider.of<UpdateDiscountProvider>(
      context,
      listen: false,
    );

    final validationError = updateProvider.validateDiscountData(
      resultDiscounts,
    );
    if (validationError != null) {
      ToastService.showError(context, validationError);
     
      return;
    }

    // Check if there are any discounts to update
    final hasDiscounts = resultDiscounts.values.any((discount) => discount > 0);
    if (!hasDiscounts) {
      ToastService.showError(context, "Please set at least one discount percentage");
      
      
      return;
    }

  

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final success = await updateProvider.updatePackageDiscounts(
        packageDiscounts: resultDiscounts,
        context: context,
      );

      // Close loading dialog
      Navigator.pop(context);

      if (success) {
        // Show success message
        ToastService.showSuccess(context, "Discounts updated successfully!");
       

        // Wait a bit before going back to show the success message
        await Future.delayed(const Duration(seconds: 2));

        // Return the discounts to the previous screen
        Navigator.pop(context, resultDiscounts);
      } else {
        // Show error message
        ToastService.showError(context,"Failed to update discounts" );
     
      }
    } catch (e) {
      // Close loading dialog
      Navigator.pop(context);
ToastService.showError(context, "An error occurred: $e");
      // Show error message
  
    }
  }

  void _resetAll() {
    setState(() {
      for (int i = 0; i < widget.packages.length; i++) {
        _packageDiscounts[i] = 0.0;
        _packageSelections[i] = false;
        _controllers[i]!.text = "0";
      }
      _selectAll = false;
      _globalController.text = "0";
      _globalDiscount = 0;
    });
  }

  void _toggleSelectAll() {
    setState(() {
      _selectAll = !_selectAll;
      for (int i = 0; i < widget.packages.length; i++) {
        _packageSelections[i] = _selectAll;
        if (_isDynamic && _selectAll) {
          _packageDiscounts[i] = _globalDiscount;
          _controllers[i]!.text = _globalDiscount.toInt().toString();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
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
      child: ResponsiveBuilder(
        builder: (context, _) {
          return Scaffold(
            backgroundColor: const Color(0xFFF4F5F4),
            appBar: GradientAppBar(
              title: "Package Management",
              onBack: () => Navigator.pop(context),
            ),
            body: GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus();
              },
              behavior: HitTestBehavior.translucent,
              child: Column(
                children: [
                  _buildTopFilterSection(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 1.h,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDynamicDiscountCard(),
                          SizedBox(height: 10.h),
                          ...List.generate(_filteredPackages.length, (i) {
                            final originalIndex = widget.packages.indexWhere(
                              (pkg) =>
                                  pkg.packageId == _filteredPackages[i].packageId,
                            );
                            return _buildPackageCard(
                              _filteredPackages[i],
                              originalIndex,
                              _controllers[originalIndex]!,
                            );
                          }),
                          SizedBox(height: 80.h),
                        ],
                      ),
                    ),
                  ),
                  _buildBottomButtons(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTopFilterSection() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 10.h),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  "Create and manage travel packages with dynamic itineraries",
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 13.sp,
                    color: const Color(0xFF303030),
                    fontWeight: FontWeight.w400,
                    height: 1.4,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              GestureDetector(
                onTap: () => _showSortBottomSheet(context),
                child: Container(
                  padding: EdgeInsets.all(isTablet ? 6.w : 8.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(5.r),
                    border: Border.all(color: const Color(0xFFDCDCDC)),
                  ),
                  child: Image.asset(
                    'assets/images/sort.png',
                    width: isTablet ? 10.w : 18.w,
                    height: isTablet ? 8.h : 14.h,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              _buildDropdown(
                _selectedStatus,
                ["All Status", "Active", "Inactive"],
                (v) {
                  setState(() {
                    _selectedStatus = v!;
                    _filterPackages();
                  });
                },
              ),
              SizedBox(width: 8.w),
              _buildDropdown(_selectedCategory, _availableCategories, (v) {
                setState(() {
                  _selectedCategory = v!;
                  _filterPackages();
                });
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return DropdownButtonHideUnderline(
      child: DropdownButton2<String>(
        isExpanded: true,
        value: value,
        items: items
            .map(
              (e) => DropdownMenuItem(
                value: e,
                child: Text(
                  e,
                  style: TextStyle(
                    color: const Color(0xFF303030),
                    fontSize: isTablet ? 7.sp : 10.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            )
            .toList(),
        onChanged: onChanged,
        buttonStyleData: ButtonStyleData(
          height: isTablet ? 22.h : 25.h,
          width: 110.w,
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5.r),
            border: Border.all(color: const Color(0xFFDCDCDC)),
            color: Colors.white,
          ),
        ),
        iconStyleData: const IconStyleData(
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Color(0xFF45474C),
          ),
        ),
      ),
    );
  }

  Widget _buildDynamicDiscountCard() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 5,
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
                "Dynamic Discount",
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 12.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF121319),
                ),
              ),
              Transform.scale(
                scale: 0.85,
                child: Theme(
                  data: Theme.of(context).copyWith(
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    focusColor: const Color.fromARGB(0, 252, 249, 249),
                    hoverColor: Colors.transparent,
                  ),
                  child: Switch(
                    value: _isDynamic,
                    onChanged: (v) => setState(() => _isDynamic = v),
                    activeColor: const Color(0xFF75985E),
                    activeTrackColor: const Color(0xFFB8D6A2),
                    inactiveThumbColor: const Color(0xFFE0E0E0),
                    inactiveTrackColor: const Color(0xFFF2F2F2),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ),
            ],
          ),
          if (_isDynamic) ...[
            SizedBox(height: 8.h),
            Row(
              children: [
                _buildGlobalPercentBox(),
                SizedBox(width: 50.w),
                _buildActionButton("Select All", _toggleSelectAll),
                SizedBox(width: 10.w),
                _buildActionButton("Reset", _resetAll),
              ],
            ),
            SizedBox(height: 8.h),
          ],
          SizedBox(height: 2.h),
          Text(
            "Apply this discount to all selected items.",
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 11.sp,
              color: const Color(0xFF74777F),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlobalPercentBox() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      width: 70.w,
      height: isTablet ? 22.h : 25.h,
      padding: EdgeInsets.only(left: 8.w, right: 4.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6.r),
        border: Border.all(color: const Color(0xFFDCDCDC)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _globalController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: false,
              ),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 12.sp,
                fontWeight: FontWeight.w600,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
              ),
              onChanged: (val) {
                if (val.isEmpty) return;
                var v = int.tryParse(val);
                if (v != null) {
                  if (v < 0) v = 0;
                  if (v > 100) v = 100;
                  _globalController.text = v.toString();
                  _globalController.selection = TextSelection.fromPosition(
                    TextPosition(offset: _globalController.text.length),
                  );
                  setState(() => _globalDiscount = (v ?? 0).toDouble());
                  if (_isDynamic) {
                    for (int i = 0; i < widget.packages.length; i++) {
                      if (_packageSelections[i] == true) {
                        _packageDiscounts[i] = (v ?? 0).toDouble();
                        _controllers[i]!.text = v.toString();
                      }
                    }
                  }
                }
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.only(left: 4.w),
            child: Text(
              "%",
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 12.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String text, VoidCallback onTap) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final isReset = text == "Reset";
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 5.h, horizontal: 0.5.w),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6.r),
            border: Border.all(color: const Color(0xFFDCDCDC)),
          ),
          child: isReset
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.refresh_rounded,
                      size: isTablet ? 12.sp : 16.sp,
                      color: const Color(0xFF303030),
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      text,
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 12.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF303030),
                      ),
                    ),
                  ],
                )
              : Text(
                  text,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 12.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF303030),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildPackageCard(
    PackageModel pkg,
    int index,
    TextEditingController c,
  ) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final discountPercent = _packageDiscounts[index] ?? 0.0;
    final isSelected = _packageSelections[index] ?? false;
    final hasDiscount = discountPercent > 0;
    final discountedPrice =
        pkg.packagePricePerPerson * (1 - discountPercent / 100);

    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
     if(_isDynamic)...[
       Checkbox(
            value: isSelected,
            activeColor: const Color(0xFF75985E),
            side: const BorderSide(
              color: Color(0xFFCBD5E1),
              width: 1.5,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4.r),
            ),
            onChanged: (val) {
              setState(() {
                _packageSelections[index] = val ?? false;
                if (_isDynamic && val == true) {
                  _packageDiscounts[index] = _globalDiscount;
                  c.text = _globalDiscount.toInt().toString();
                }
              });
            },
          ),],
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: pkg.images.isNotEmpty
                ? Image.network(
                    pkg.images.first.fullImageUrl,
                    width: isTablet ? 60.w : 70.w,
                    height: isTablet ? 50.h : 60.h,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: isTablet ? 60.w : 70.w,
                        height: isTablet ? 50.h : 60.h,
                        color: Colors.grey[300],
                        child: Icon(Icons.image, size: isTablet ? 20.w : 24.w),
                      );
                    },
                  )
                : Container(
                    width: isTablet ? 60.w : 70.w,
                    height: isTablet ? 50.h : 60.h,
                    color: Colors.grey[300],
                    child: Icon(Icons.image, size: isTablet ? 20.w : 24.w),
                  ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pkg.packageName,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: isTablet ? 7.sp : 12.sp,
                    color: const Color(0xFF121319),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 3.h),
                Text(
                  pkg.packageCategoryName,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 10.sp,
                    color: const Color(0xFF74777F),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 5.h),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: pkg.status
                            ? const Color(0xFFE8F5E8)
                            : const Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Text(
                        pkg.status ? "Active" : "Inactive",
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 9.sp,
                          color: pkg.status
                              ? const Color(0xFF2E7D32)
                              : const Color(0xFFB3261E),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    // SizedBox(width: 8.w),
                    // Text(
                    //   "${pkg.numberOfDays} Days",
                    //   style: TextStyle(
                    //     fontSize: 9.sp,
                    //     color: const Color(0xFF74777F),
                    //   ),
                    // ),
                    // SizedBox(width: 8.w),
                    // Text(
                    //   "Max ${pkg.maximumNoOfPerson} Persons",
                    //   style: TextStyle(
                    //     fontSize: 9.sp,
                    //     color: const Color(0xFF74777F),
                    //   ),
                    // ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "₹ ${discountedPrice.toStringAsFixed(0)}",
                style: TextStyle(
                  color: const Color(0xFF3B7A57),
                  fontWeight: FontWeight.w700,
                  fontSize: isTablet ? 7.sp : 12.sp,
                ),
              ),
              if (hasDiscount)
                Text(
                  "₹ ${pkg.packagePricePerPerson.toStringAsFixed(0)}",
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 10.sp,
                    color: const Color(0xFF9E9E9E),
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              SizedBox(height: 6.h),
              Container(
                width: isTablet ? 50.w : 55.w,
                height: isTablet ? 22.h : 25.h,
                padding: EdgeInsets.only(left: 6.w, right: 4.w),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFDCDCDC)),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: c,
                        enabled: !_isDynamic,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: const InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: (val) {
                          var v = int.tryParse(val.trim()) ?? 0;
                          if (v < 0) v = 0;
                          if (v > 100) v = 100;
                          c.text = v.toString();
                          c.selection = TextSelection.fromPosition(
                            TextPosition(offset: c.text.length),
                          );
                          setState(
                            () => _packageDiscounts[index] = v.toDouble(),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: 2.w),
                      child: Text(
                        "%",
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButtons() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    vertical: isTablet ? 8.h : 10.h,
                  ),
                  side: const BorderSide(color: Color(0xFFBDBDBD)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                child: Text(
                  "Cancel",
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: isTablet ? 7.sp : 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: ElevatedButton(
                onPressed: _applyDiscount,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    vertical: isTablet ? 8.h : 10.h,
                  ),
                  backgroundColor: const Color(0xFF75985E),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                child: Text(
                  "Update Discount",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isTablet ? 7.sp : 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
