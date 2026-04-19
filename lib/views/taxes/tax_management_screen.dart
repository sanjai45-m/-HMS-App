import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/widgets/navigation_helper/navigation_helper.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/utils/permission_helper.dart';
import '../../providers/tax/tax_provider_with_pagination.dart';
import '../../widgets/taxes/tax_card.dart';
import 'new_tax_screen.dart';

class TaxManagementScreen extends StatefulWidget {
  const TaxManagementScreen({super.key});

  @override
  State<TaxManagementScreen> createState() => _TaxManagementScreenState();
}

class _TaxManagementScreenState extends State<TaxManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _showSearch = false;
  final ScrollController _scrollController = ScrollController();
  Timer? _debounceTimer;
  bool get isTablet => ScreenUtil().screenWidth > 600;
  bool _canCreate = false;


  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaxProvider>().fetchTaxes(context: context,
    getAll: true
      );
    });
    _scrollController.addListener(_scrollListener);
    _setupSearchListener();
    _loadPermissions();
  }
  void _scrollListener() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      context.read<TaxProvider>().loadMoreTaxes();
    }
  }

  void _setupSearchListener() {
    _searchController.addListener(() {
      _debounceSearch();
    });
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("taxes");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }



  void _debounceSearch() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;

      final provider = context.read<TaxProvider>();
      provider.searchTaxes(_searchController.text, context);
    });
  }

  void _resetSearchAndRefresh() {
    final provider = context.read<TaxProvider>();
    provider.setSearchTerm('',context);
    provider.refreshTaxes();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showSortBottomSheet(BuildContext context) {
    final taxProvider = context.read<TaxProvider>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (modalContext) {
        return SafeArea(
          top: false,
          child: Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: isTablet ? -35.h : -55.h,
                child: GestureDetector(
                  onTap: () => Navigator.pop(modalContext),
                  child: Container(
                    width: isTablet ? 30.w : 45.w,
                    height: isTablet ? 30.h : 45.h,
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
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 15.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(14.r),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 6,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: StatefulBuilder(
                  builder: (context, setModalState) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              'assets/images/sort.png',
                              width: 18.w,
                              height: 18.h,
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
                            // Clear button - only show when there's active sorting
                            if (taxProvider.selectedOrderBy.isNotEmpty)
                              GestureDetector(
                                onTap: () {
                                  setModalState(() {
                                    taxProvider.clearSorting();
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                    vertical: 4.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(4.r),
                                  ),
                                  child: Text(
                                    "Clear",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: Colors.grey.shade700,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            SizedBox(width: 8.w),
                            GestureDetector(
                              onTap: () => Navigator.pop(modalContext),
                              child: Icon(
                                Icons.close,
                                size: isTablet ? 12.sp : 20.w,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20.h),
                        _buildSortOption(
                          setModalState,
                          taxProvider,
                          field: "Tax Name",
                          value: "taxName",

                        ),
                        _buildSortOption(
                          setModalState,
                          taxProvider,
                          field: "Tax Percentage",
                          value: "percentage",
                        ),
                        SizedBox(height: 12.h),
                        Divider(height: 1.h, color: Colors.grey.shade300),
                        SizedBox(height: 10.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Selected Sorting",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: const Color(0xFF90929E),
                                    ),
                                  ),
                                  Text(
                                    _getSelectedSortText(taxProvider),
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                // Cancel button
                                GestureDetector(
                                  onTap: () {
                                    Navigator.pop(modalContext);
                                  },
                                  child: Container(
                                    width: isTablet ? 55.w : 70.w,
                                    height: isTablet ? 24.h : 30.h,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade200,
                                      borderRadius: BorderRadius.circular(5.r),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      "Cancel",
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 10.w),
                                // Apply button
                                GestureDetector(
                                  onTap: () {

                                    taxProvider.fetchTaxes(context: context,
                                      orderby: taxProvider.selectedOrderBy,
                                      order: taxProvider.selectedOrder,
                                    );
                                    Navigator.pop(modalContext);
                                  },
                                  child: Container(
                                    width: isTablet ? 55.w : 70.w,
                                    height: isTablet ? 24.h : 30.h,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF75985E),
                                      borderRadius: BorderRadius.circular(5.r),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      "Apply",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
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

  String _getSelectedSortText(TaxProvider taxProvider) {
    if (taxProvider.selectedOrderBy.isEmpty) return "None";
    switch (taxProvider.selectedOrderBy) {
      case 'taxName':
        return taxProvider.selectedOrder == 'asc'
            ? 'Tax Name (A to Z)'
            : 'Tax Name (Z to A)';
      case 'percentage':
        return taxProvider.selectedOrder == 'asc'
            ? 'Tax % (Low to High)'
            : 'Tax % (High to Low)';
      default:
        return "None";
    }
  }

  Widget _buildSortOption(
    StateSetter setModalState,
    TaxProvider taxProvider, {
    required String field,
    required String value,
  }) {
    final isSelected = taxProvider.selectedOrderBy == value;
    String? displayOrder;
    if (value == "taxName") {
      displayOrder = taxProvider.selectedOrder == 'desc' ? "Z to A" : "A to Z";
    } else if (value == "percentage") {
      displayOrder = taxProvider.selectedOrder == 'desc'
          ? "High to Low"
          : "Low to High";
    }

    return GestureDetector(
      onTap: () {
        setModalState(() {
          if (isSelected) {
            // If already selected, clear the sorting
            final newOrder = taxProvider.selectedOrder == 'asc'
                ? 'desc'
                : 'asc';
            taxProvider.setSorting(value, newOrder);
          } else {
            // Select new field with default ascending order
            taxProvider.setSorting(value, 'asc');
          }
        });
      },
      child: Container(
        height: 34.h,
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
                fontSize: isTablet ? 8.sp : 12.sp,
                color: isSelected ? Colors.black : const Color(0xFF6B6B6B),
              ),
            ),
            if (isSelected)
              Row(
                children: [
                  Text(
                    displayOrder ?? "",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      color: const Color(0xFF90929E),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Icon(
                    taxProvider.selectedOrder == 'desc'
                        ? Icons.arrow_downward_rounded
                        : Icons.arrow_upward_rounded,
                    size: 14.sp,
                    color: const Color(0xFF90929E),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerLoading(bool isTablet) {
    return ListView.separated(
      padding: EdgeInsets.only(top: 8.h, bottom: 80.h),
      itemCount: 6,
      separatorBuilder: (_, __) => SizedBox(height: isTablet ? 5.h : 10.h),
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            padding: EdgeInsets.all(isTablet ? 8.w : 12.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5.r),
              border: Border.all(color: const Color(0xFFF4F4F6)),
            ),
            child: Row(
              children: [
                Container(
                  height: isTablet ? 30.r : 36.r,
                  width: isTablet ? 30.r : 36.r,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: isTablet ? 8.h : 12.h,
                        width: double.infinity,
                        color: Colors.white,
                      ),
                      SizedBox(height: 6.h),
                      Container(
                        height: isTablet ? 8.h : 10.h,
                        width: 150.w,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.w),
                Container(
                  height: isTablet ? 16.h : 20.h,
                  width: isTablet ? 40.w : 60.w,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadMoreIndicator() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF75985E)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          await NavigationHelper.navigateToMasterControl(context);
        }
      },
      child: ResponsiveBuilder(
        builder: (context, sizingInfo) {
          final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;

          return Scaffold(
            backgroundColor: const Color(0xFFF4F5F4),
            appBar: PreferredSize(
              preferredSize: Size.fromHeight(isTablet ? 120.h : 80.h),
              child: _buildAppBar(context),
            ),
            body: Consumer<TaxProvider>(
              builder: (context, taxProvider, child) {
                return Stack(
                  children: [
                    RefreshIndicator(
                      onRefresh: () async {
                        await taxProvider.refreshTaxes();
                      },
                      child: GestureDetector(
                        onTap: () => FocusScope.of(context).unfocus(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTopFilterSection(taxProvider),
                            SizedBox(height: 2.h),
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                child: Builder(
                                  builder: (context) {
                                    if (taxProvider.isLoading &&
                                        taxProvider.taxes.isEmpty) {
                                      return _buildShimmerLoading(isTablet);
                                    }

                                    if (taxProvider.errorMessage != null &&
                                        taxProvider.taxes.isEmpty) {
                                      return _errorStateWidget(
                                        taxProvider.errorMessage!,
                                      );
                                    }

                                    if (taxProvider.taxes.isEmpty &&
                                        _searchController.text.isNotEmpty) {
                                      return _emptyStateWidget(
                                        "No taxes found for '${_searchController.text}'",
                                      );
                                    }

                                    if (taxProvider.taxes.isEmpty) {
                                      return _emptyStateWidget(
                                        "No Taxes Added Yet",
                                      );
                                    }

                                    var filteredTaxes = taxProvider.taxes;

                                    return ListView.separated(
                                      controller: _scrollController,
                                      padding: EdgeInsets.only(
                                        top: 2.h,
                                        bottom: 80.h,
                                      ),
                                      itemCount:
                                          filteredTaxes.length +
                                          (taxProvider.isLoading ? 1 : 0),
                                      separatorBuilder: (_, __) =>
                                          SizedBox(height: isTablet ? 5.h : 2.h),
                                      itemBuilder: (context, index) {
                                        if (index == filteredTaxes.length) {
                                          return _buildLoadMoreIndicator();
                                        }

                                        final tax = filteredTaxes[index];
                                        final taxDate = _parseDate(
                                          tax.createdDate,
                                        );

                                        bool showDate = true;
                                        if (index > 0) {
                                          final prevDate = _parseDate(
                                            filteredTaxes[index - 1].createdDate,
                                          );
                                          if (prevDate.year == taxDate.year &&
                                              prevDate.month == taxDate.month &&
                                              prevDate.day == taxDate.day) {
                                            showDate = false;
                                          }
                                        }

                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            if (showDate)
                                              Padding(
                                                padding: EdgeInsets.symmetric(
                                                  vertical: 5.h,
                                                ),
                                                child: Row(
                                                  children: [
                                                    Image.asset(
                                                      "assets/images/date.png",
                                                      height: isTablet
                                                          ? 12.h
                                                          : 15.h,
                                                      color: Color(0xFF6B6E7B),
                                                      width: isTablet
                                                          ? 12.w
                                                          : 15.w,
                                                    ),
                                                    SizedBox(width: 5.w),
                                                    Text(
                                                      _formatDisplayDate(taxDate),
                                                      style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Color(0xFF6B6E7B),
                                                        fontSize: isTablet
                                                            ? 7.sp
                                                            : 12.sp,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            TaxCard(
                                              taxId: tax.taxId.toString(),
                                              taxName: tax.taxName,
                                              percentage:
                                                  "${tax.percentage.toStringAsFixed(1)}%",
                                              status: tax.status
                                                  ? "Active"
                                                  : "Inactive",
                                              description:
                                                  tax.description ??
                                                  "No description available",
                                              createdOn: _formatDate(
                                                tax.createdDate,
                                              ),
                                              updatedOn: tax.updatedDate != null
                                                  ? _formatDate(tax.updatedDate!)
                                                  : "Not updated",
                                              mappedTaxes: tax.mappedTaxes,
                                              canEditAndDelete: _canCreate,
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_canCreate)
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 30.h),
                        child: _buildAddButton(),
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  DateTime _parseDate(String dateString) {
    try {
      return DateTime.parse(dateString);
    } catch (e) {
      return DateTime.now();
    }
  }

  String _formatDisplayDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return "${date.day} ${_getMonthName(date.month)} ${date.year}";
    } catch (e) {
      return dateString;
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  Widget _buildTopFilterSection(TaxProvider taxProvider) => Container(
    color: Colors.white,
    padding: EdgeInsets.fromLTRB(15.w, 12.h, 15.w, 10.h),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "Create and manage travel packages with dynamic itineraries",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  color: const Color(0xFF080808),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => _showSortBottomSheet(context),
              child: Container(
                height: isTablet ? 20.h : 30.h,
                width: isTablet ? 20.w : 30.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5.r),
                  border: Border.all(color: const Color(0xFFEDEDED)),
                ),
                padding: EdgeInsets.all(isTablet ? 4.w : 6.w),
                child: Image.asset('assets/images/sorts.png'),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        DropdownButtonHideUnderline(
          child: DropdownButton2<String>(
            isExpanded: true,
            value: taxProvider.selectedStatusFilter,
            items: [
              DropdownMenuItem(
                value: "All Status",
                child: Text(
                  "All Status",
                  style: TextStyle(
                    color: Color(0xFF303030),
                    fontSize: isTablet ? 7.sp : 12,
                  ),
                ),
              ),
              DropdownMenuItem(
                value: "Active",
                child: Text(
                  "Active",
                  style: TextStyle(
                    color: Color(0xFF303030),
                    fontSize: isTablet ? 7.sp : 12,
                  ),
                ),
              ),
              DropdownMenuItem(
                value: "Inactive",
                child: Text(
                  "Inactive",
                  style: TextStyle(
                    color: Color(0xFF303030),
                    fontSize: isTablet ? 7.sp : 12,
                  ),
                ),
              ),
            ],
            onChanged: (v) {
              if (v != null) {
                taxProvider.setStatusFilter(v);
                taxProvider.fetchTaxes(context: context);
              }
            },
            buttonStyleData: ButtonStyleData(
              height: isTablet ? 24.h : 32.h,
              width: isTablet ? 100.w : 130.w,
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(5.r),
                border: Border.all(color: const Color(0xFFF4F4F6)),
              ),
            ),
            iconStyleData: const IconStyleData(
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Color(0xFF45474C),
              ),
            ),
            dropdownStyleData: DropdownStyleData(
              maxHeight: 200.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5.r),
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildAddButton() => GestureDetector(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const NewTaxScreen()),
      );
    },
    child: Container(
      width: isTablet ? 100.w : 130.w,
      height: isTablet ? 28.h : 35.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF75985E), Color(0xFF567A3F)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(5.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0x5975985E),
            blurRadius: 30,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/add_round.png',
            width: isTablet ? 12.w : 15.w,
            height: isTablet ? 12.h : 15.h,
          ),
          SizedBox(width: 5.w),
          Text(
            "Add New Tax",
            style: TextStyle(
              color: Colors.white,
              fontSize: isTablet ? 8.sp : 13.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildAppBar(BuildContext context) => Container(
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
          onTap: () {
            if (_showSearch) {
              setState(() {
                _showSearch = false;
                _searchController.clear();
                context.read<TaxProvider>().setSearchTerm('',context);
              });
            } else if (Navigator.canPop(context)) {
              NavigationHelper.navigateToMasterControl(context);
            }
          },
          child: Image.asset(
            'assets/images/white_back_button.png',
            width: isTablet ? 20.w : 26.w,
            height: isTablet ? 20.h : 26.h,
            fit: BoxFit.contain,
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, animation) =>
                FadeTransition(opacity: animation, child: child),
            child: _showSearch
                ? _buildSearchBar(context)
                : Text(
                    "Tax Management",
                    key: const ValueKey('title'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: isTablet ? 8.sp : 14.sp,
                    ),
                  ),
          ),
        ),
        GestureDetector(
          onTap: () => setState(() => _showSearch = !_showSearch),
          child: Image.asset(
            'assets/images/header_search.png',
            width: isTablet ? 20.w : 26.w,
            height: isTablet ? 20.h : 26.h,
          ),
        ),
      ],
    ),
  );

  Widget _buildSearchBar(BuildContext context) {
    final taxProvider = context.read<TaxProvider>();

    return Container(
      key: const ValueKey('search'),
      height: isTablet ? 28.h : 30.h,
      margin: EdgeInsets.symmetric(horizontal: 10.w),
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8.r),
      ),
      alignment: Alignment.center,
      child: TextField(
        controller: _searchController,
        autofocus: true,
        cursorColor: Colors.white,
        textAlign: TextAlign.start,
        textAlignVertical: TextAlignVertical.center,
        style: TextStyle(
          color: Colors.white,
          fontSize: isTablet ? 8.sp : 14.sp,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: "Search Tax",
          hintStyle: TextStyle(
            color: Colors.white70,
            fontSize: isTablet ? 8.sp : 13.sp,
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
          suffixIcon: _searchController.text.isNotEmpty
              ? GestureDetector(
                  onTap: () {
                    _searchController.clear();
                    _resetSearchAndRefresh();
                    // Force refresh the provider state
                    taxProvider.refreshTaxes();
                  },
                  child: Icon(
                    Icons.close,
                    color: Colors.white,
                    size: isTablet ? 10.sp : 18,
                  ),
                )
              : null,
        ),
        onChanged: (value) {},
      ),
    );
  }

  Widget _emptyStateWidget(String message) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/tax.png',
              width: isTablet ? 150.w : 200.w,
              height: isTablet ? 100.h : 150.h,
            ),
            SizedBox(height: 12.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 14.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              'You havent added any taxes yet. Create tax entries to manage billing efficiently',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: const Color(0xff606A77),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorStateWidget(String error) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 50, color: Colors.red),
          SizedBox(height: 12.h),
          Text(
            error,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 14.sp,
              fontWeight: FontWeight.w600,
              color: Colors.red,
            ),
          ),
          SizedBox(height: 12.h),
          ElevatedButton(
            onPressed: () => context.read<TaxProvider>().fetchTaxes(context: context),
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF75985E)),
            child: Text('Retry', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
