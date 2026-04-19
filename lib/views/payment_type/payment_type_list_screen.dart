import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/helpers.dart';
import 'package:hms_backoffice/core/utils/permission_helper.dart';
import 'package:provider/provider.dart';

import '../../models/payment_method/payment_method_model.dart';
import '../../providers/payment_method/payment_method_provider.dart';
import 'create_payment_type_screen.dart';

class PaymentTypeListScreen extends StatefulWidget {
  const PaymentTypeListScreen({super.key});

  @override
  State<PaymentTypeListScreen> createState() => _PaymentTypeListScreenState();
}

class _PaymentTypeListScreenState extends State<PaymentTypeListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearching = false;
  bool _canCreate = false;
  String? _selectedStatusFilter = "By Status";

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<PaymentMethodProvider>();
      provider.clearFilters();
      _loadInitialData();
    });

    _setupSearchListener();
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("payment_method");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    final provider = context.read<PaymentMethodProvider>();
    provider.resetData();
    await _fetchDataWithCurrentFilters();
  }

  void _loadInitialData() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<PaymentMethodProvider>();
      provider.clearFilters();
      await _refreshData();
    });
  }

  void _setupSearchListener() {
    _searchController.addListener(() {
      if (_isSearching) {
        final provider = context.read<PaymentMethodProvider>();
        provider.setSearchTerm(_searchController.text.trim());
        provider.resetData();
        _fetchDataWithCurrentFilters();
      }
    });
  }

  Future<void> _fetchDataWithCurrentFilters() async {
    final provider = context.read<PaymentMethodProvider>();
    final statusType = _getStatusTypeFromFilter(_selectedStatusFilter);
    provider.resetData();

    await provider.fetchPaymentMethods(
      statusType: statusType,
      searchTerm: _searchController.text.trim(),
    );
  }

  String _getStatusTypeFromFilter(String? filter) {
    switch (filter) {
      case "Active":
        return "active";
      case "Inactive":
        return "inactive";
      default:
        return "all";
    }
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (_isSearching) {
        _searchFocusNode.requestFocus();
      } else {
        _searchFocusNode.unfocus();
        _searchController.clear();
        final provider = context.read<PaymentMethodProvider>();
        provider.setSearchTerm(null);
        provider.resetData();
        _fetchDataWithCurrentFilters();
      }
    });
  }

  Widget _buildDefaultAppBar() {
    final isTablet = MediaQuery.of(context).size.width > 600;
    return Row(
      key: const ValueKey('defaultAppBar'),
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () => handleBackAction(context, BackAction.goToMenu),
          child: Image.asset(
            'assets/images/white_back_button.png',
            width: isTablet ? 20.w : 26.w,
            height: isTablet ? 20.h : 26.h,
            fit: BoxFit.contain,
          ),
        ),
        Expanded(
          child: Text(
            "Payment Methods",
            key: const ValueKey('title'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: isTablet ? 8.sp : 13.sp,
            ),
          ),
        ),
        GestureDetector(
          onTap: _toggleSearch,
          child: Image.asset(
            'assets/images/header_search.png',
            width: isTablet ? 20.w : 26.w,
            height: isTablet ? 20.h : 26.h,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchAppBar() {
    final isTablet = MediaQuery.of(context).size.width > 600;

    return Row(
      key: const ValueKey('searchAppBar'),
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () => handleBackAction(context, BackAction.goToMenu),
          child: Image.asset(
            'assets/images/white_back_button.png',
            width: isTablet ? 20.w : 26.w,
            height: isTablet ? 20.h : 26.h,
            fit: BoxFit.contain,
          ),
        ),
        Expanded(
          child: Container(
            key: const ValueKey('search'),
            height: isTablet ? 26.h : 28.h,
            margin: EdgeInsets.symmetric(horizontal: 10.w),
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              autofocus: true,
              cursorColor: Colors.white,
              textAlign: TextAlign.start,
              style: TextStyle(
                color: Colors.white,
                fontSize: isTablet ? 8.sp : 14.sp,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: "Search payment method...",
                hintStyle: TextStyle(
                  color: Colors.white70,
                  fontSize: isTablet ? 7.sp : 11.sp,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 8.h),
              ),
            ),
          ),
        ),
        GestureDetector(
          onTap: _toggleSearch,
          child: Image.asset(
            'assets/images/header_search.png',
            width: isTablet ? 20.w : 26.w,
            height: isTablet ? 20.h : 26.h,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorWidget(String error) {
    final isTablet = MediaQuery.of(context).size.width > 600;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: isTablet ? 40.w : 50.w,
              color: Colors.red,
            ),
            SizedBox(height: 16.h),
            Text(
              error,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 16.sp,
                color: Colors.red,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: _fetchDataWithCurrentFilters,
              child: const Text("Retry"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingWidget() {
    final isTablet = MediaQuery.of(context).size.width > 600;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            SizedBox(height: 16.h),
            Text(
              "Loading payment methods...",
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyWidget() {
    final isTablet = MediaQuery.of(context).size.width > 600;
    return SizedBox(
      height: 351.h,
      width: 346.w,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 288.h,
              width: 288.w,
              child: Icon(Icons.payment, size: 100.sp, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            const Text(
              "You haven't added any payment methods yet.",
              style: TextStyle(
                color: Colors.black87,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "Create one to begin managing payment methods.",
              style: TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;

    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) async {
        if (!didPop) {
          await handleBackAction(context, BackAction.goToMenu);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F5F4),
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(isTablet ? 120.h : 80.h),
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
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (Widget child, Animation<double> animation) =>
                  FadeTransition(opacity: animation, child: child),
              child: _isSearching
                  ? _buildSearchAppBar()
                  : _buildDefaultAppBar(),
            ),
          ),
        ),

        body: Consumer<PaymentMethodProvider>(
          builder:
              (
                BuildContext context,
                PaymentMethodProvider provider,
                Widget? child,
              ) {
                final displayPaymentMethods = provider.getDisplayPaymentMethods(
                  _selectedStatusFilter ?? "By Status",
                );
                final isLoading = provider.isLoadingForFilter(
                  _selectedStatusFilter ?? "By Status",
                );
                final errorMessage = provider.errorMessage;

                return Stack(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 16.w : 13.w,
                            vertical: isTablet ? 6.h : 12.h,
                          ),
                          decoration: const BoxDecoration(color: Colors.white),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "View and control your payment methods easily.",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  color: Colors.black87,
                                ),
                              ),
                              SizedBox(height: isTablet ? 8.h : 10.h),
                              Row(
                                children: [
                                  SizedBox(
                                    width: 90.w,
                                    child: _buildFilterDropdown(
                                      items: const [
                                        "By Status",
                                        "Active",
                                        "Inactive",
                                      ],
                                      currentValue: _selectedStatusFilter!,
                                      onChanged: (String val) {
                                        setState(
                                          () => _selectedStatusFilter = val,
                                        );
                                        final provider = context
                                            .read<PaymentMethodProvider>();
                                        provider.resetData();
                                        _fetchDataWithCurrentFilters();
                                        if (val == "By Status") {
                                          provider.clearStatusFilter();
                                        }
                                      },
                                      isTablet: isTablet,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 5.h),

                        Expanded(
                          child: Center(
                            child: Container(
                              constraints: isTablet
                                  ? BoxConstraints(maxWidth: 600.w)
                                  : null,
                              padding: EdgeInsets.symmetric(
                                horizontal: isTablet ? 16.w : 13.w,
                              ),
                              child: Column(
                                children: [
                                  if (errorMessage != null &&
                                      displayPaymentMethods.isEmpty)
                                    Expanded(
                                      child: _buildErrorWidget(errorMessage),
                                    )
                                  else if (isLoading &&
                                      displayPaymentMethods.isEmpty)
                                    Expanded(child: _buildLoadingWidget())
                                  else if (displayPaymentMethods.isEmpty)
                                    Expanded(
                                      child: SingleChildScrollView(
                                        child: _buildEmptyWidget(),
                                      ),
                                    )
                                  else
                                    Expanded(
                                      child: ListView.builder(
                                        itemCount: displayPaymentMethods.length,
                                        itemBuilder:
                                            (BuildContext context, int index) {
                                              return paymentMethodCard(
                                                displayPaymentMethods[index],
                                              );
                                            },
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    // if (_canCreate)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: isTablet ? 15.h : 20.h,
                      child: Center(
                        child: SizedBox(
                          width: isTablet ? 0.25.sw : 0.50.sw,
                          child: ElevatedButton.icon(
                            icon: Image.asset(
                              "assets/images/add.png",
                              color: Colors.white,
                              height: isTablet ? 10.r : 16.r,
                            ),
                            onPressed: () => pushFast(
                              context,
                              const CreatePaymentTypeScreen(),
                              ms: 100,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF7EA56C),
                              padding: EdgeInsets.symmetric(
                                vertical: isTablet ? 7.h : 11.h,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              elevation: 4.r,
                            ),
                            label: Text(
                              "Add Payment Method",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
        ),
      ),
    );
  }

  Widget paymentMethodCard(PaymentMethodItem paymentMethod) {
    final isTablet = 1.sw > 600;

    return GestureDetector(
      onTap: () => pushFast(
        context,
        CreatePaymentTypeScreen(
          paymentMethodData: paymentMethod,
          canEditAndDelete: _canCreate,
        ),
        ms: 100,
      ),
      child: Padding(
        padding: EdgeInsets.only(left: 10.w, right: 10.w),
        child: Container(
          margin: EdgeInsets.only(bottom: isTablet ? 6.h : 10.h),
          padding: EdgeInsets.all(isTablet ? 10.r : 12.r),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(isTablet ? 8.r : 12.r),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                height: isTablet ? 30.h : 35.h,
                width: isTablet ? 30.w : 35.w,
                decoration: const BoxDecoration(
                  color: Color(0xFFF1F5FF),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    Icons.payment,
                    size: isTablet ? 16.sp : 15.sp,
                    color: Colors.blue,
                  ),
                ),
              ),

              SizedBox(width: isTablet ? 8.w : 12.w),

              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        paymentMethod.name,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 6.w : 10.w,
                        vertical: isTablet ? 2.h : 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: paymentMethod.isActive
                            ? Colors.green.withOpacity(0.1)
                            : Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: paymentMethod.isActive
                              ? const Color(0xFFBEEBC8)
                              : Colors.red.shade200,
                        ),
                      ),
                      child: Text(
                        paymentMethod.isActive ? "Active" : "Inactive",
                        style: TextStyle(
                          color: paymentMethod.isActive
                              ? const Color(0xFF1FA155)
                              : Colors.red,
                          fontSize: isTablet ? 7.sp : 10.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _buildFilterDropdown({
  required List<String> items,
  required String currentValue,
  required Function(String) onChanged,
  required bool isTablet,
}) {
  final uniqueItems = items.toSet().toList();

  final String safeCurrentValue = uniqueItems.contains(currentValue)
      ? currentValue
      : (uniqueItems.isNotEmpty ? uniqueItems[0] : "By Status");

  return Container(
    height: 25.h,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(5.r),
      border: Border.all(color: const Color(0xFFD0D5DD)),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton2<String>(
        value: safeCurrentValue,
        isExpanded: true,
        dropdownStyleData: DropdownStyleData(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            color: Colors.white,
            border: Border.all(color: const Color(0xFFD0D5DD)),
          ),
          elevation: 2,
          offset: const Offset(0, -2),
        ),
        buttonStyleData: ButtonStyleData(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          height: 25.h,
          width: double.infinity,
        ),
        iconStyleData: IconStyleData(
          icon: Icon(
            Icons.keyboard_arrow_down_outlined,
            size: isTablet ? 13.sp : 20.sp,
            color: const Color(0xFF667085),
          ),
        ),
        items: uniqueItems.map((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(
              value,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 10.sp,
                color: Colors.black,
              ),
            ),
          );
        }).toList(),
        onChanged: (String? newValue) {
          if (newValue != null) {
            onChanged(newValue);
          }
        },
      ),
    ),
  );
}
