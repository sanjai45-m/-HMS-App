import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/constant.dart';
import '../../models/laundary_product/laundary_product_model.dart';
import '../../providers/laundary_product/get_laundry_product_provider.dart';
import '../../providers/laundary_product/laundry_service_provider.dart';
import 'laundry_request_model.dart';

class ProductServiceEntry {
  final LaundryProduct product;
  final int serviceId;
  final String serviceName;
  final double price;

  ProductServiceEntry(
    this.product,
    this.serviceId,
    this.serviceName,
    this.price,
  );
}

class AddLaundryItemsScreen extends StatefulWidget {
  final List<LaundryItemModel> initialSelection;

  const AddLaundryItemsScreen({super.key, required this.initialSelection});

  @override
  State<AddLaundryItemsScreen> createState() => _AddLaundryItemsScreenState();
}

class _AddLaundryItemsScreenState extends State<AddLaundryItemsScreen> {
  late List<LaundryProduct> _catalog;
  bool _isLoadingProducts = true;
  bool _isLoadingServices = true;
  String? _errorMessage;

  // CHANGED: Now tracks per (productId_serviceId)
  late Map<String, int> _selectedQuantities = {};

  // Service state
  final LaundryServiceProvider _serviceProvider = LaundryServiceProvider();
  List<Map<String, dynamic>> _serviceOptions = []; // List of {id, name}
  List<Map<String, dynamic>> _selectedServices = []; // List of {name, id}

  final Color _themeGreen = const Color(0xFF75985E);

  // NEW: Generate display entries per (product + service)
  List<ProductServiceEntry> get _displayItems {
    final List<ProductServiceEntry> items = [];

    for (final product in _catalog) {
      if (product.status != true) continue;
      final relevantServiceMaps = _selectedServices.isEmpty
          ? product.serviceMaps
          : product.serviceMaps.where(
              (sm) => _selectedServices.any((s) => s['id'] == sm.serviceId),
            );

      for (final serviceMap in relevantServiceMaps) {
        if (serviceMap.prices <= 0) continue;

        final serviceName =
            _serviceOptions.firstWhere(
                  (s) => s['id'] == serviceMap.serviceId,
                  orElse: () => {'name': 'Unknown'},
                )['name']
                as String;
        final key = '${product.laundryProductId}_${serviceMap.serviceId}';
        final hasExistingQuantity =
            _selectedQuantities.containsKey(key) &&
            _selectedQuantities[key]! > 0;
        final isCurrentlySelected = _selectedServices.any(
          (s) => s['id'] == serviceMap.serviceId,
        );

        items.add(
          ProductServiceEntry(
            product,
            serviceMap.serviceId,
            serviceName,
            serviceMap.prices,
          ),
        );
      }
    }

    return items;
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoadingProducts = true;
      _isLoadingServices = true;
      _errorMessage = null;
    });

    try {
      // Load services
      final serviceSuccess = await _serviceProvider.fetchLaundryServices();

      if (serviceSuccess && mounted) {
        final services = _serviceProvider.laundryServices;
        setState(() {
          _serviceOptions = services.map((service) {
            return {
              'id': service.laundryServiceId,
              'name': service.laundryServiceName,
            };
          }).toList();
          _isLoadingServices = false;
          if (widget.initialSelection.isNotEmpty) {
            final List<Map<String, dynamic>> restoredServices = [];
            for (var item in widget.initialSelection) {
              // Check if this service is already in our restored list
              if (!restoredServices.any((s) => s['id'] == item.serviceId)) {
                final option = _serviceOptions.firstWhere(
                  (opt) => opt['id'] == item.serviceId,
                  orElse: () => {},
                );
                if (option.isNotEmpty) restoredServices.add(option);
              }
            }
            _selectedServices = restoredServices;
          }
          // AUTO-SELECT FIRST SERVICE IF NONE SELECTED
          else if (_serviceOptions.isNotEmpty && _selectedServices.isEmpty) {
            _selectedServices.add(_serviceOptions.first);
          }
        });
      } else if (mounted) {
        setState(() {
          _errorMessage =
              _serviceProvider.errorMessage ?? "Failed to load services";
          _isLoadingServices = false;
        });
      }

      // Load products
      final productProvider = GetLaundryProductProvider();
      final productSuccess = await productProvider.fetchAllLaundryProducts();

      if (productSuccess && mounted) {
        // Initialize quantities from initial selection using (productId, serviceId)
        final Map<String, int> initialQuantities = {};
        for (final item in widget.initialSelection) {
          initialQuantities['${item.productId}_${item.serviceId}'] =
              item.quantity;
        }

        setState(() {
          _catalog = productProvider.laundryProducts;
          _selectedQuantities = initialQuantities;
          _isLoadingProducts = false;
        });
      } else if (mounted) {
        setState(() {
          _errorMessage =
              productProvider.errorMessage ?? "Failed to load products";
          _isLoadingProducts = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = "Error loading data: ${e.toString()}";
          _isLoadingProducts = false;
          _isLoadingServices = false;
        });
      }
    }
  }

  void _updateQuantity(LaundryProduct product, int serviceId, int newQty) {
    final key = '${product.laundryProductId}_$serviceId';
    setState(() {
      if (newQty <= 0) {
        _selectedQuantities.remove(key);
      } else {
        _selectedQuantities[key] = newQty.clamp(1, 99);
      }
    });
  }

  void _submitSelection() {
    final List<LaundryItemModel> selected = [];

    for (final product in _catalog) {
      for (final serviceMap in product.serviceMaps) {
        final String key =
            '${product.laundryProductId}_${serviceMap.serviceId}';
        final qty = _selectedQuantities[key] ?? 0;

        if (qty > 0) {
          final serviceName =
              _serviceOptions.firstWhere(
                    (s) => s['id'] == serviceMap.serviceId,
                    orElse: () => {'name': 'Unknown'},
                  )['name']
                  as String;

          selected.add(
            LaundryItemModel(
              name: product.name,
              rate: serviceMap.prices,
              quantity: qty,
              imageAsset: product.imageUrl ?? '',
              serviceType: serviceName,
              productId: product.laundryProductId,
              serviceId: serviceMap.serviceId,
            ),
          );
        }
      }
    }

    Navigator.pop(context, selected);
  }

  // APP BAR
  PreferredSizeWidget _buildAppBar(bool isTablet) {
    return PreferredSize(
      preferredSize: Size.fromHeight(isTablet ? 90.h : 80.h),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF75985E), Color(0xFF567A3F)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Image.asset(
                    'assets/images/white_back_button.png',
                    width: isTablet ? 20.w : 26.w,
                    height: isTablet ? 20.h : 26.h,
                  ),
                ),
                Text(
                  "Add Laundry Items",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: isTablet ? 8.sp : 12.sp,
                  ),
                ),
                SizedBox(width: 33.w),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showServiceDropdown(
    BuildContext context,
    TapDownDetails details,
  ) async {
    if (_serviceOptions.isEmpty) return;

    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;

    final availableServices = _serviceOptions.where((service) {
      return !_selectedServices.any(
        (selected) => selected['id'] == service['id'],
      );
    }).toList();

    if (availableServices.isEmpty) return;

    final Map<String, dynamic>? result = await showMenu<Map<String, dynamic>>(
      context: context,
      position: RelativeRect.fromRect(
        details.globalPosition & const Size(40, 40),
        Offset.zero & overlay.size,
      ),
      items: availableServices.map((service) {
        return PopupMenuItem<Map<String, dynamic>>(
          value: service,
          child: Text(service['name']),
        );
      }).toList(),
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
    );

    if (result != null && mounted) {
      setState(() {
        _selectedServices.add(result);
      });
    }
  }

  Widget _buildServiceHeaderText(bool isTablet) {
    final double labelFont = isTablet ? 7.sp : 12.sp;
    final double descFont = isTablet ? 7.sp : 12.sp;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          margin: EdgeInsets.fromLTRB(
            16.w,
            isTablet ? 12.h : 16.h,
            16.w,
            isTablet ? 8.h : 10.h,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: isTablet ? 12.w : 16.w,
            vertical: isTablet ? 10.h : 14.h,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Service${_selectedServices.length > 1 ? 's' : ''}",
                style: TextStyle(
                  fontSize: labelFont,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF303030),
                ),
              ),
              if (_isLoadingServices)
                SizedBox(
                  width: isTablet ? 12.w : 16.w,
                  height: isTablet ? 12.h : 16.h,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(_themeGreen),
                  ),
                )
              else if (_serviceOptions.isEmpty)
                Text(
                  "No services",
                  style: TextStyle(
                    fontSize: labelFont,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF6B7280),
                  ),
                )
              else
                GestureDetector(
                  onTapDown: (details) =>
                      _showServiceDropdown(context, details),
                  child: Row(
                    children: [
                      Text(
                        _selectedServices.isNotEmpty
                            ? "${_selectedServices.length} selected"
                            : "Select",
                        style: TextStyle(
                          fontSize: labelFont,
                          fontWeight: FontWeight.w500,
                          color: _selectedServices.isEmpty
                              ? const Color(0xFF6B7280)
                              : const Color(0xFF303030),
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: isTablet ? 8.sp : 12.sp,
                        color: Colors.grey[400],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),

        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Select service type, then choose items and quantities.",
                style: TextStyle(
                  fontSize: descFont,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF4B5563),
                  height: 1.4,
                ),
              ),
              SizedBox(height: 4.h),
              if (_selectedServices.isNotEmpty)
                Wrap(
                  spacing: 8.w,
                  runSpacing: 4.h,
                  children: _selectedServices.map((service) {
                    return Chip(
                      label: Text(
                        service['name'],
                        style: TextStyle(
                          fontSize: isTablet ? 6.sp : 10.sp,
                          color: _themeGreen,
                        ),
                      ),
                      backgroundColor: _themeGreen.withOpacity(0.1),
                      deleteIcon: Icon(
                        Icons.close,
                        size: isTablet ? 10.sp : 14.sp,
                      ),
                      onDeleted: () {
                        setState(() {
                          _selectedServices.remove(service);
                        });
                      },
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
        SizedBox(height: 10.h),
      ],
    );
  }

  Widget _buildQuantityButton(
    LaundryProduct product,
    int serviceId,
    int currentQty,
    bool isTablet,
  ) {
    final double btnHeight = isTablet ? 26.h : 34.h;
    final double btnWidth = isTablet ? 65.w : 80.w;
    final double labelFont = isTablet ? 7.sp : 12.sp;
    final double qtyFont = isTablet ? 7.sp : 12.sp;
    final double iconSize = isTablet ? 12.sp : 16.sp;

    if (currentQty == 0) {
      return SizedBox(
        height: btnHeight,
        width: btnWidth,
        child: OutlinedButton(
          onPressed: () => _updateQuantity(product, serviceId, 1),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: _themeGreen, width: 1.2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6.r),
            ),
            padding: EdgeInsets.zero,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add,
                color: _themeGreen,
                size: isTablet ? 10.sp : 14.sp,
              ),
              SizedBox(width: 3.w),
              Text(
                "ADD",
                style: TextStyle(
                  color: _themeGreen,
                  fontWeight: FontWeight.w700,
                  fontSize: labelFont,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      height: btnHeight,
      width: btnWidth,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          InkWell(
            onTap: () => _updateQuantity(product, serviceId, currentQty - 1),
            child: Icon(Icons.remove, size: iconSize, color: _themeGreen),
          ),
          Text(
            currentQty.toString().padLeft(2, '0'),
            style: TextStyle(
              fontSize: qtyFont,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF111827),
            ),
          ),
          InkWell(
            onTap: () => _updateQuantity(product, serviceId, currentQty + 1),
            child: Icon(Icons.add, size: iconSize, color: _themeGreen),
          ),
        ],
      ),
    );
  }

  // NEW: Row per (product + service)
  Widget _buildServiceSpecificItemRow(
    ProductServiceEntry entry,
    bool isTablet,
  ) {
    final String key = '${entry.product.laundryProductId}_${entry.serviceId}';
    final int currentQty = _selectedQuantities[key] ?? 0;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 16.w,
        vertical: isTablet ? 8.h : 12.h,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child:
                entry.product.imageUrl != null &&
                    entry.product.imageUrl!.isNotEmpty
                ? Image.network(
                    BaseUrl.imageUrl + entry.product.imageUrl!,
                    width: isTablet ? 40.w : 54.w,
                    height: isTablet ? 40.h : 54.h,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        _buildPlaceholderImage(isTablet),
                  )
                : _buildPlaceholderImage(isTablet),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${entry.product.name} - ${entry.serviceName}',
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 13.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF111827),
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "₹ ${entry.price.toStringAsFixed(2)}",
                  style: TextStyle(
                    fontSize: isTablet ? 6.sp : 11.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF111827),
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Rate Inclusive of GST",
                  style: TextStyle(
                    fontSize: isTablet ? 6.sp : 11.sp,
                    color: const Color(0xFF6B7280),
                  ),
                ),
                if (entry.product.serviceNames.isNotEmpty)
                  Text(
                    "Available for: ${entry.product.serviceNames.join(', ')}",
                    style: TextStyle(
                      fontSize: isTablet ? 5.sp : 9.sp,
                      color: Colors.grey[600],
                    ),
                  ),
              ],
            ),
          ),
          _buildQuantityButton(
            entry.product,
            entry.serviceId,
            currentQty,
            isTablet,
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderImage(bool isTablet) {
    return Container(
      width: isTablet ? 40.w : 54.w,
      height: isTablet ? 40.h : 54.h,
      color: Colors.grey[200],
      alignment: Alignment.center,
      child: Icon(
        Icons.local_laundry_service,
        color: Colors.grey[400],
        size: isTablet ? 20.sp : 24.sp,
      ),
    );
  }

  Widget _buildFullWidthDash() {
    return LayoutBuilder(
      builder: (context, c) {
        final width = c.maxWidth;
        const dashWidth = 6.0;
        const dashSpace = 4.0;
        final count = (width / (dashWidth + dashSpace)).floor();

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
            (_) => Container(
              width: dashWidth,
              height: 1,
              color: Colors.grey.shade300,
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadingState(bool isTablet) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(_themeGreen),
          ),
          SizedBox(height: 16.h),
          Text(
            "Loading laundry items...",
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 12.sp,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(bool isTablet) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            color: Colors.red,
            size: isTablet ? 40.sp : 48.sp,
          ),
          SizedBox(height: 16.h),
          Text(
            _errorMessage ?? "Failed to load data",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 12.sp,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(height: 20.h),
          ElevatedButton(
            onPressed: _loadData,
            style: ElevatedButton.styleFrom(
              backgroundColor: _themeGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            child: Text(
              "Retry",
              style: TextStyle(
                color: Colors.white,
                fontSize: isTablet ? 7.sp : 12.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton(bool isTablet) {
    final hasSelectedItems = _selectedQuantities.values.any((qty) => qty > 0);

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
            onTap: hasSelectedItems ? _submitSelection : null,
            child: Container(
              height: isTablet ? 32.h : 42.h,
              decoration: BoxDecoration(
                color: hasSelectedItems ? _themeGreen : Colors.grey[300],
                borderRadius: BorderRadius.circular(6.r),
              ),
              alignment: Alignment.center,
              child: Text(
                "Continue",
                style: TextStyle(
                  color: hasSelectedItems ? Colors.white : Colors.grey[600],
                  fontSize: isTablet ? 7.sp : 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final bool isTablet =
            sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        return Scaffold(
          backgroundColor: const Color(0xFFF4F5F4),
          appBar: _buildAppBar(isTablet),
          body: Column(
            children: [
              _buildServiceHeaderText(isTablet),
              Expanded(
                child: _isLoadingProducts
                    ? _buildLoadingState(isTablet)
                    : _errorMessage != null
                    ? _buildErrorState(isTablet)
                    : SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(16.w, 0.h, 16.w, 16.h),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: const Color(0xFFE2E8F0),
                              width: 1,
                            ),
                          ),
                          child: ListView.separated(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            padding: EdgeInsets.only(bottom: 12.h, top: 4.h),
                            itemCount: _displayItems.length,
                            separatorBuilder: (_, __) => Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: _buildFullWidthDash(),
                            ),
                            itemBuilder: (ctx, i) =>
                                _buildServiceSpecificItemRow(
                                  _displayItems[i],
                                  isTablet,
                                ),
                          ),
                        ),
                      ),
              ),
            ],
          ),
          bottomNavigationBar: _buildBottomButton(isTablet),
        );
      },
    );
  }
}
