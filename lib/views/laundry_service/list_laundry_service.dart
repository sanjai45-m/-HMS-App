import 'dart:async';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/utils/helpers.dart';
import '../../core/utils/permission_helper.dart';
import '../../models/laundry_service/laundry_service_model.dart';
import '../../providers/laundry_service/list_laundry_service_provider.dart';
import 'add_laundry_service.dart';
import 'laundry_service_details_screen.dart';

class ListLaundryInvoiceScreen extends StatefulWidget {
  const ListLaundryInvoiceScreen({super.key});

  @override
  State<ListLaundryInvoiceScreen> createState() =>
      _ListLaundryInvoiceScreenState();
}

class _ListLaundryInvoiceScreenState extends State<ListLaundryInvoiceScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounceTimer;
  bool _isSearching = false;
  String? _selectedStatusFilter = "By Status";
  bool _canCreate = true;

  @override
  void initState() {
    super.initState();
    _setupSearchListener();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<LaundryInvoicePaginationProvider>();
      provider.reset();
      provider.setFilters(getAll: false);
      provider.fetchLaundryInvoices();
    });

    _scrollController.addListener(() {
      final provider = context.read<LaundryInvoicePaginationProvider>();
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          provider.hasMore &&
          !provider.isLoading &&
          provider.pagination != null &&
          provider.pagination!.totalPages > 1) {
        provider.fetchLaundryInvoices(loadMore: true);
      }
    });
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("laundryservice");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }

  final Map<String, String?> _statusFilterMap = {
    "By Status": null,
    "Not Paid": "Open",
    "PartialPaid": "PartialPaid",
    "Paid": "Paid",
  };

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _setupSearchListener() {
    _searchController.addListener(() {
      if (!_isSearching) return;

      _debounceTimer?.cancel();
      _debounceTimer = Timer(const Duration(milliseconds: 500), () {
        final provider = context.read<LaundryInvoicePaginationProvider>();

        // Get current status filter value
        final currentStatus = _statusFilterMap[_selectedStatusFilter];
        final searchText = _searchController.text.trim();

        print('🔍 Search with status: $currentStatus, search: $searchText');

        provider.reset();
        provider.setFilters(
          search: searchText.isEmpty ? null : searchText,
          status: currentStatus, // ✅ PRESERVE the status filter
          getAll: searchText.isNotEmpty,
        );

        provider.fetchLaundryInvoices();
      });
    });
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;

      if (_isSearching) {
        // Entering search mode
        _searchFocusNode.requestFocus();

        // Make API call with current status filter (no search term)
        final provider = context.read<LaundryInvoicePaginationProvider>();
        final currentStatus = _statusFilterMap[_selectedStatusFilter];

        print('🔍 Entering search mode with status: $currentStatus');

        provider.reset();
        provider.setFilters(
          search: null,
          status: currentStatus, // ✅ PRESERVE the status filter
          getAll: false,
        );
        provider.fetchLaundryInvoices();
      } else {
        // Exiting search mode
        _searchFocusNode.unfocus();
        _searchController.clear();

        final provider = context.read<LaundryInvoicePaginationProvider>();
        final currentStatus = _statusFilterMap[_selectedStatusFilter];

        print('🔍 Exiting search mode with status: $currentStatus');

        provider.reset();
        provider.setFilters(
          search: null,
          status: currentStatus, // ✅ PRESERVE the status filter
          getAll: false,
        );
        provider.fetchLaundryInvoices();
      }
    });
  }

  void _handleStatusFilterChange(String? value) {
    setState(() {
      _selectedStatusFilter = value;
    });

    final provider = context.read<LaundryInvoicePaginationProvider>();
    final statusValue = _statusFilterMap[value];

    print(
      '📊 Status filter changed to: $statusValue, isSearching: $_isSearching',
    );

    provider.reset();

    // When changing status filter, always preserve search state
    if (_isSearching) {
      // If in search mode, preserve the search term
      final searchText = _searchController.text.trim();
      provider.setFilters(
        status: statusValue,
        search: searchText.isEmpty ? null : searchText,
        getAll: searchText.isNotEmpty,
      );
    } else {
      // If not in search mode, just apply status filter
      provider.setFilters(status: statusValue, search: null, getAll: false);
    }

    provider.fetchLaundryInvoices();
  }

  Map<String, List<LaundryInvoiceItemModel>> _groupInvoicesByDate(
    List<LaundryInvoiceItemModel> invoices,
  ) {
    final Map<String, List<LaundryInvoiceItemModel>> grouped = {};

    for (final invoice in invoices) {
      final dateKey = DateFormat('dd MMM yyyy').format(invoice.createdDate);

      grouped.putIfAbsent(dateKey, () => []);
      grouped[dateKey]!.add(invoice);
    }

    return grouped;
  }

  Widget _buildDefaultAppBar() {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      key: const ValueKey('defaultAppBar'),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: isTablet ? 20.w : 29.w,
            height: isTablet ? 20.h : 30.h,
            child: GestureDetector(
              onTap: () => handleBackAction(context, BackAction.goToMenu),
              child: Image.asset(
                'assets/images/green_back.png',
                fit: BoxFit.contain,
              ),
            ),
          ),

          Expanded(
            child: Text(
              "Laundry Invoice",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: isTablet ? 8.sp : 13.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          GestureDetector(
            onTap: _toggleSearch,
            child: Image.asset(
              'assets/images/search_image.png',
              width: isTablet ? 20.w : 29.w,
              height: isTablet ? 20.h : 30.h,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAppBar() {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      key: const ValueKey('searchAppBar'),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () => handleBackAction(context, BackAction.goToMenu),
            child: Image.asset(
              'assets/images/green_back.png',
              width: isTablet ? 20.w : 29.w,
              height: isTablet ? 20.h : 30.h,
              fit: BoxFit.contain,
            ),
          ),
          SizedBox(width: 5.w),
          Expanded(
            child: Container(
              height: isTablet ? 26.h : 30.h,
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                autofocus: true,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isTablet ? 8.sp : 13.sp,
                ),
                cursorColor: Colors.white,
                onChanged: (_) {},
                decoration: InputDecoration(
                  fillColor: Colors.white.withOpacity(0.2),
                  filled: true,
                  hintText: "Search Laundry Invoice...",
                  hintStyle: TextStyle(
                    color: Colors.white,
                    fontSize: isTablet ? 8.sp : 13.sp,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 15.w,
                    vertical: 5.h,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 5.w),
          SizedBox(
            width: isTablet ? 20.w : 29.w,
            height: isTablet ? 20.h : 30.h,
            child: GestureDetector(
              onTap: _toggleSearch,
              child: Image.asset(
                'assets/images/search_image.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          await handleBackAction(context, BackAction.goToMenu);
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: const Color(0xFFF4F5F4),
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(isTablet ? 120.h : 80.h),
          child: Container(
            decoration: isTablet
                ? const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF75985E), Color(0xFF567A3F)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  )
                : const BoxDecoration(color: Color(0xFF75985E)),
            padding: isTablet
                ? EdgeInsets.only(
                    top: 45.h,
                    left: 12.w,
                    right: 12.w,
                    bottom: 5.h,
                  )
                : EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 10.h,
                    left: 12.w,
                    right: 12.w,
                    bottom: 5.h,
                  ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) =>
                  FadeTransition(opacity: animation, child: child),
              child: _isSearching
                  ? _buildSearchAppBar()
                  : _buildDefaultAppBar(),
            ),
          ),
        ),
        body: Consumer<LaundryInvoicePaginationProvider>(
          builder: (context, provider, child) {
            final groupedInvoices = _groupInvoicesByDate(provider.invoices);
            final dateKeys = groupedInvoices.keys.toList();

            return Column(
              children: [
                Container(
                  padding: EdgeInsets.all(10.w),
                  color: Colors.white,
                  child: Row(
                    children: [
                      SizedBox(
                        width: 100.w,
                        child: _buildFilterDropdown(
                          items: _statusFilterMap.keys.toList(),
                          currentValue: _selectedStatusFilter!,
                          onChanged: _handleStatusFilterChange,
                          isTablet: isTablet,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: provider.isLoading && provider.invoices.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : provider.invoices.isEmpty
                      ? _emptyStateWidget(context, "No laundry invoices yet")
                      : ListView.builder(
                          controller: _scrollController,
                          itemCount: dateKeys.length,
                          itemBuilder: (context, index) {
                            final dateKey = dateKeys[index];
                            final invoices = groupedInvoices[dateKey]!;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildDateHeader(dateKey, isTablet),
                                ...invoices.map(
                                  (invoice) => laundryInvoiceCard(
                                    context: context,
                                    invoice: invoice,
                                    onTap: () async {
                                      final result = await pushFast(
                                        context,
                                        LaundryInvoiceDetailsScreen(
                                          invoice: invoice,
                                          canEditAndDelete: _canCreate,
                                        ),
                                        ms: 100,
                                      );

                                      if (result == true) {
                                        final provider = context
                                            .read<
                                              LaundryInvoicePaginationProvider
                                            >();

                                        provider.reset();
                                        provider.setFilters(getAll: false);
                                        provider.fetchLaundryInvoices();
                                      }
                                    },
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
        floatingActionButton: _canCreate
            ? isTablet
                  ? Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 25.h),
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final result = await pushFast(
                              context,
                              AddLaundryService(),
                              ms: 100,
                            );
                            if (result != null) {
                              final provider = context
                                  .read<LaundryInvoicePaginationProvider>();
                              provider.reset();
                              provider.setFilters(getAll: false);
                              provider.fetchLaundryInvoices();
                            }
                          },
                          icon: Image.asset(
                            "assets/images/addexpense.png",
                            height: 10.h,
                            width: 10.h,
                          ),
                          label: Text(
                            "Add Laundry Invoice",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 8.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff75985E),
                            padding: EdgeInsets.symmetric(
                              vertical: 8.h,
                              horizontal: 12.w,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            elevation: 7,
                            shadowColor: const Color(0x5975985E),
                          ),
                        ),
                      ),
                    )
                  : Padding(
                      padding: EdgeInsets.fromLTRB(0, 0, 70.w, 25.h),
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final result = await pushFast(
                            context,
                            AddLaundryService(),
                            ms: 100,
                          );
                          if (result == true) {
                            final provider = context
                                .read<LaundryInvoicePaginationProvider>();
                            provider.reset();
                            provider.setFilters(getAll: false);
                            provider.fetchLaundryInvoices();
                          }
                        },
                        icon: Image.asset(
                          "assets/images/addexpense.png",
                          height: 16.h,
                          width: 16.h,
                        ),
                        label: Text(
                          "Add Laundry Invoice",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xff75985E),
                          padding: EdgeInsets.symmetric(
                            vertical: 7.h,
                            horizontal: 12.w,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          elevation: 7,
                          shadowColor: const Color(0x5975985E),
                        ),
                      ),
                    )
            : null,
      ),
    );
  }

  Widget _buildDateHeader(String date, bool isTablet) {
    return Padding(
      padding: EdgeInsets.only(left: 12.w, top: 10.h, bottom: 6.h),
      child: Text(
        date,
        style: TextStyle(
          fontSize: isTablet ? 8.sp : 12.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildFilterDropdown({
    required List<String> items,
    required String currentValue,
    required Function(String?) onChanged,
    required bool isTablet,
  }) {
    return Container(
      height: 25.5.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5.r),
        border: Border.all(color: const Color(0xFFD0D5DD)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton2<String>(
          value: currentValue,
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
          items: items.map((String value) {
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
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _emptyStateWidget(BuildContext context, String message) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight * 0.9),
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/images/empty_laundary.png',
                      width: isTablet ? 100.w : 150.w,
                      height: isTablet ? 100.h : 150.h,
                      fit: BoxFit.contain,
                    ),
                    SizedBox(height: 15.h),
                    SizedBox(
                      width: isTablet ? 400.w : 320.w,
                      child: Column(
                        children: [
                          Text(
                            message,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 13.sp,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                              height: 1.5,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'No laundry services yet. Add items to start building your laundry services.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 11.sp,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.3,
                              height: 1.4,
                              color: const Color(0xff606A77),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget laundryInvoiceCard({
    required BuildContext context,
    required LaundryInvoiceItemModel invoice,
    VoidCallback? onTap,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;
    print("Account: ${invoice.accountName}");
    print("Payment: ${invoice.paymentMethod}");
    print("Due: ${invoice.dueDate}");

    Color _getInvoiceStatusColor(String? status) {
      if (status == null) return Colors.grey;

      final value = status.trim().toLowerCase();

      if (value == 'open') {
        return Colors.red;
      } else if (value == 'partialpaid') {
        return Colors.orange;
      } else if (value == 'paid') {
        return Colors.green;
      } else if (value == 'completed') {
        return Colors.blue;
      } else {
        return Colors.grey;
      }
    }

    final statusColor = _getInvoiceStatusColor(invoice.status);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.symmetric(
          vertical: isTablet ? 10.h : 6.h,
          horizontal: 14.w,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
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
                Expanded(
                  child: Text(
                    "${invoice.invoiceNumber} - ${invoice.vendorName ?? "Vendor"}",
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.baseTextStyle().copyWith(
                      fontSize: isTablet ? 8.sp : 12.5.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),

                SizedBox(width: 10.w),
                Flexible(
                  child: Text(
                    "₹${invoice.totalAmount.toStringAsFixed(2)}",
                    textAlign: TextAlign.right,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.baseTextStyle().copyWith(
                      fontSize: isTablet ? 9.sp : 12.5.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 4.h),

            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 10.w,
                    runSpacing: 2.h,
                    children: [
                      RichText(
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          style: AppTextStyles.baseTextStyle().copyWith(
                            fontSize: isTablet ? 7.sp : 11.sp,
                            color: const Color(0xff6B7280),
                          ),
                          children: [
                            const TextSpan(text: "Paid: "),
                            TextSpan(
                              text: "₹${invoice.paidAmount.toStringAsFixed(2)}",
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF6FCF97),
                              ),
                            ),
                          ],
                        ),
                      ),
                      RichText(
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          style: AppTextStyles.baseTextStyle().copyWith(
                            fontSize: isTablet ? 7.sp : 11.sp,
                            color: const Color(0xff6B7280),
                          ),
                          children: [
                            const TextSpan(text: "Bal: "),
                            TextSpan(
                              text:
                                  "₹${invoice.balanceAmount.toStringAsFixed(2)}",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: invoice.balanceAmount > 0
                                    ? const Color(0xFFFF6B6B)
                                    : const Color(0xFF6FCF97),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                SizedBox(
                  width: isTablet ? 50.w : 70.w,
                  child: Container(
                    alignment: Alignment.center,
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? 8.w : 6.w,
                      vertical: isTablet ? 2.h : 1.h,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(5.r),
                      border: Border.all(color: statusColor),
                    ),
                    child: Text(
                      invoice.status.toLowerCase() == 'open'
                          ? 'Not Paid'
                          : invoice.status,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.baseTextStyle().copyWith(
                        fontSize: isTablet ? 6.sp : 10.sp,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
