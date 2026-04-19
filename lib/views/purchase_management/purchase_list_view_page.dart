import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/purchase_management/purchase_details_page.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/helpers.dart';
import '../../core/utils/permission_helper.dart';
import '../../models/purchase/purchase_list_response.dart';
import '../../providers/purchase/purchase_list_provider.dart';
import '../menu/menu_screen.dart';
import 'create_purchase_page.dart';

class PurchaseListViewPage extends StatefulWidget {
  final bool fromRestaurantDashboard;

  const PurchaseListViewPage({super.key, this.fromRestaurantDashboard = false});

  @override
  State<PurchaseListViewPage> createState() => _PurchaseListViewPageState();
}

class _PurchaseListViewPageState extends State<PurchaseListViewPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? selectedSort;
  String? sortBy;
  late ScrollController _paidPurchaseScrollController;
  late ScrollController _unPaidPurchaseScrollController;
  late ScrollController _partiallyPaidPurchaseScrollController;
  bool _canCreate = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    _paidPurchaseScrollController = ScrollController()
      ..addListener(_onPaidPurchaseScroll);
    _unPaidPurchaseScrollController = ScrollController()
      ..addListener(_onUnPaidPurchaseScroll);
    _partiallyPaidPurchaseScrollController = ScrollController()
      ..addListener(_onPartiallyPaidPurchaseScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<PurchaseListProvider>(
        context,
        listen: false,
      );
      provider.fetchPurchaseList(paymentStatus: "Paid");
      provider.fetchPurchaseList(paymentStatus: "not paid");
      provider.fetchPurchaseList(paymentStatus: "Partially paid");
    });
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("purchaseorder");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }

  void _onPaidPurchaseScroll() {
    final provider = Provider.of<PurchaseListProvider>(context, listen: false);
    if (_paidPurchaseScrollController.position.pixels >=
            _paidPurchaseScrollController.position.maxScrollExtent - 200 &&
        !provider.isPaidLoading &&
        provider.hasMorePaid) {
      provider.fetchPurchaseList(loadMore: true, paymentStatus: 'Paid');
    }
  }

  void _onUnPaidPurchaseScroll() {
    final provider = Provider.of<PurchaseListProvider>(context, listen: false);
    if (_unPaidPurchaseScrollController.position.pixels >=
            _unPaidPurchaseScrollController.position.maxScrollExtent - 200 &&
        !provider.isUnpaidLoading &&
        provider.hasMoreUnpaid) {
      provider.fetchPurchaseList(loadMore: true, paymentStatus: 'not paid');
    }
  }

  void _onPartiallyPaidPurchaseScroll() {
    final provider = Provider.of<PurchaseListProvider>(context, listen: false);
    if (_partiallyPaidPurchaseScrollController.position.pixels >=
            _partiallyPaidPurchaseScrollController.position.maxScrollExtent -
                200 &&
        !provider.isPartialLoading &&
        provider.hasMorePartial) {
      provider.fetchPurchaseList(
        loadMore: true,
        paymentStatus: 'Partially paid',
      );
    }
  }

  Map<String, String> _mapSortOptionToApiField(String selectedSort) {
    switch (selectedSort) {
      case "Vendor Name":
        return {"orderBy": "vendorName"};
      case "Date":
        return {"orderBy": "purchaseDate"};
      case "Due Date":
        return {"orderBy": "dueDate"};
      case "Balanced Due":
        return {"orderBy": "balancedAmount"};
      case "Expense Amount":
        return {"orderBy": "totalCost"};
      case "Created Time":
        return {"orderBy": "createdDate"};
      case "Last Modified Time":
        return {"orderBy": "updatedDate"};
      default:
        return {"orderBy": "vendorName"};
    }
  }

  @override
  void dispose() {
    _paidPurchaseScrollController.dispose();
    _unPaidPurchaseScrollController.dispose();
    _partiallyPaidPurchaseScrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Widget _buildPurchaseItem(PurchaseItem item, bool isTablet) {
    return GestureDetector(
      onTap: () {
        pushFast(
          context,
          PurchaseDetailsPage(purchaseItem: item, canEditAndDelete: _canCreate),
          ms: 100,
          useRootNavigator: true,
        );
      },
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 3.h),
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A000000),
              offset: Offset(0, 4),
              blurRadius: 25,
              spreadRadius: 0,
            ),
          ],
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16.5.r,
              backgroundColor: const Color(0xffDDB373),
              child: Image.asset(
                "assets/images/pur.png",
                height: isTablet ? 13.h : 16.h,
                width: isTablet ? 13.h : 16.h,
                fit: BoxFit.contain,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.vendorName,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: isTablet ? 8.sp : 13.sp,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    "Purchase : ${item.purchaseNumber}",
                    style: TextStyle(
                      color: const Color(0xff6B6E7B),
                      fontSize: isTablet ? 7.sp : 11.5.sp,
                    ),
                  ),
                  Text(
                    "Status: ${item.paymentStatus} | Balance: ₹${item.balanceAmount.toStringAsFixed(2)}",
                    style: TextStyle(
                      color: const Color(0xff6B6E7B),
                      fontSize: isTablet ? 6.sp : 10.sp,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              "₹ ${item.totalCost.toStringAsFixed(2)}",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: isTablet ? 8.sp : 13.sp,
                color: Colors.black,
              ),
            ),
            SizedBox(width: 6.w),
            Image.asset(
              "assets/images/out.png",
              height: isTablet ? 13.h : 14.h,
              width: isTablet ? 13.h : 14.h,
              fit: BoxFit.contain,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPurchaseList(
    List<PurchaseItem> purchases,
    bool isLoading,
    bool isTablet,
    String tabName,
  ) {
    if (isLoading && purchases.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (purchases.isEmpty) {
      return _emptyStateWidget("No $tabName Purchases Found");
    }

    return Container(
      color: const Color(0xffF9F9F9),
      child: ListView.builder(
        controller: tabName == "Paid"
            ? _paidPurchaseScrollController
            : tabName == "Not Paid"
            ? _unPaidPurchaseScrollController
            : _partiallyPaidPurchaseScrollController,
        padding: EdgeInsets.only(top: 2.h, bottom: 80.h),
        itemCount: purchases.length + (isLoading ? 1 : 0),
        itemBuilder: (context, index) {
          if (index < purchases.length) {
            return _buildPurchaseItem(purchases[index], isTablet);
          } else {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(child: CircularProgressIndicator()),
            );
          }
        },
      ),
    );
  }

  Widget _buildDebugInfo(PurchaseListProvider provider, bool isTablet) {
    return Container(
      padding: EdgeInsets.all(8.w),
      margin: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: Colors.grey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Debug Info:",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: isTablet ? 8.sp : 12.sp,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            "Paid: ${provider.paidPurchases.length} items",
            style: TextStyle(fontSize: isTablet ? 7.sp : 11.sp),
          ),
          Text(
            "Unpaid: ${provider.unPaidPurchases.length} items",
            style: TextStyle(fontSize: isTablet ? 7.sp : 11.sp),
          ),
          Text(
            "Partial: ${provider.partiallyPaidPurchases.length} items",
            style: TextStyle(fontSize: isTablet ? 7.sp : 11.sp),
          ),
          if (provider.errorMessage != null)
            Text(
              "Error: ${provider.errorMessage}",
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 11.sp,
                color: Colors.red,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PurchaseListProvider>(
      builder: (context, provider, _) {
        return ResponsiveBuilder(
          builder: (context, sizingInfo) {
            final isTablet =
                sizingInfo.deviceScreenType == DeviceScreenType.tablet;
            bool isFilterApplied =
                selectedSort?.isNotEmpty == true || sortBy?.isNotEmpty == true;

            return PopScope(
              canPop: false,
              onPopInvoked: (didPop) async {
                if (didPop) return;
                await handleBackAction(context, BackAction.goToMenu);
              },
              child: Scaffold(
                backgroundColor: const Color(0xffF9F9F9),
                appBar: PreferredSize(
                  preferredSize: Size.fromHeight(120.h),
                  child: Container(
                    decoration: const BoxDecoration(color: Color(0xFF75985E)),
                    padding: EdgeInsets.only(
                      top: 45.h,
                      left: 12.w,
                      right: 12.w,
                      bottom: 5.h,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () {
                            if (widget.fromRestaurantDashboard) {
                              pushFast(
                                context,
                                MenuScreen(),
                                ms: 100,
                                useRootNavigator: true,
                              );
                            } else {
                              pushFast(
                                context,
                                MenuScreen(),
                                ms: 100,
                              );                            }
                          },
                          child: SizedBox(
                            height: isTablet ? 20.h : 30.h,
                            width: isTablet ? 20.w : 29.w,
                            child: Image.asset(
                              widget.fromRestaurantDashboard
                                  ? 'assets/images/menu.png'
                                  : 'assets/images/green_back.png',
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            "Purchase Order",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isTablet ? 8.sp : 13.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: isTablet ? 20.h : 30.h,
                          width: isTablet ? 20.w : 29.w,
                        ),
                      ],
                    ),
                  ),
                ),
                body: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                      color: Colors.white,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Text(
                                "List of all your Purchase",
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: isTablet ? 8.sp : 14.sp,
                                  color: Colors.black,
                                ),
                              ),
                              const Spacer(),
                              if (provider.errorMessage != null)
                                IconButton(
                                  icon: Icon(Icons.error, color: Colors.red),
                                  onPressed: () {
                                    provider.clearError();
                                    // Refresh all tabs
                                    provider.fetchPurchaseList(
                                      paymentStatus: "Paid",
                                    );
                                    provider.fetchPurchaseList(
                                      paymentStatus: "not paid",
                                    );
                                    provider.fetchPurchaseList(
                                      paymentStatus: "Partially paid",
                                    );
                                  },
                                ),
                              InkWell(
                                onTap: () async {
                                  final result = await showSortBySheet(
                                    context,
                                    isFilterApplied: isFilterApplied,
                                  );

                                  if (result == null) return;

                                  if (result.containsKey('reset')) {
                                    setState(() {
                                      selectedSort = null;
                                      sortBy = null;
                                    });

                                    provider.setPaidSorting(
                                      orderBy: "",
                                      order: "",
                                    );
                                    provider.setUnpaidSorting(
                                      orderBy: "",
                                      order: "",
                                    );
                                    provider.setPartialSorting(
                                      orderBy: "",
                                      order: "",
                                    );

                                    provider.fetchPurchaseList(
                                      paymentStatus: "Paid",
                                    );
                                    provider.fetchPurchaseList(
                                      paymentStatus: "not paid",
                                    );
                                    provider.fetchPurchaseList(
                                      paymentStatus: "Partially paid",
                                    );
                                    return;
                                  }
                                  final sortFieldMap = _mapSortOptionToApiField(
                                    result['sortBy'],
                                  );
                                  final orderBy = sortFieldMap["orderBy"];
                                  final order = result['ascending'] == true
                                      ? "asc"
                                      : "desc";

                                  setState(() {
                                    selectedSort = result['sortBy'];
                                    sortBy = orderBy;
                                  });

                                  provider.setPaidSorting(
                                    orderBy: orderBy!,
                                    order: order,
                                  );
                                  provider.setUnpaidSorting(
                                    orderBy: orderBy,
                                    order: order,
                                  );
                                  provider.setPartialSorting(
                                    orderBy: orderBy,
                                    order: order,
                                  );

                                  provider.fetchPurchaseList(
                                    paymentStatus: "Paid",
                                  );
                                  provider.fetchPurchaseList(
                                    paymentStatus: "not paid",
                                  );
                                  provider.fetchPurchaseList(
                                    paymentStatus: "Partially paid",
                                  );
                                },

                                child: Container(
                                  height: isTablet ? 20.h : 33.h,
                                  width: isTablet ? 20.h : 33.h,
                                  decoration: BoxDecoration(
                                    color: const Color(0xffF9F9F9),
                                    borderRadius: BorderRadius.circular(6.r),
                                    border: isFilterApplied
                                        ? Border.all(
                                            color: const Color(0xff75985E),
                                            width: 1.5,
                                          )
                                        : null,
                                  ),
                                  child: Center(
                                    child: Image.asset(
                                      "assets/images/sort1.png",
                                      height: isTablet ? 10.h : 19.h,
                                      width: isTablet ? 10.h : 19.h,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Transform.translate(
                            offset: const Offset(-40, 0),
                            child: TabBar(
                              controller: _tabController,
                              isScrollable: true,
                              labelColor: const Color(0xff1FA155),
                              unselectedLabelColor: Colors.black,
                              indicator: const UnderlineTabIndicator(
                                borderSide: BorderSide(
                                  color: Color(0xff1FA155),
                                  width: 2.5,
                                ),
                              ),
                              indicatorSize: TabBarIndicatorSize.label,
                              dividerColor: Colors.transparent,
                              labelPadding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                              ),
                              padding: EdgeInsets.zero,
                              labelStyle: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: isTablet ? 7.sp : 12.sp,
                              ),
                              tabs: const [
                                Tab(text: "Paid"),
                                Tab(text: "Not Paid"),
                                Tab(text: "Partially Paid"),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Debug info - remove in production
                    // _buildDebugInfo(provider, isTablet),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildPurchaseList(
                            provider.paidPurchases,
                            provider.isPaidLoading,
                            isTablet,
                            "Paid",
                          ),
                          _buildPurchaseList(
                            provider.unPaidPurchases,
                            provider.isUnpaidLoading,
                            isTablet,
                            "Not Paid",
                          ),
                          _buildPurchaseList(
                            provider.partiallyPaidPurchases,
                            provider.isPartialLoading,
                            isTablet,
                            "Partially Paid",
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                floatingActionButton: _canCreate
                    ? isTablet
                          ? Align(
                              alignment: Alignment.bottomCenter,
                              child: Padding(
                                padding: EdgeInsets.only(bottom: 25.h),
                                child: Container(
                                  decoration: BoxDecoration(
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x5975985E),
                                        offset: Offset(0, 4),
                                        blurRadius: 30,
                                        spreadRadius: 0,
                                      ),
                                    ],
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  child: ElevatedButton.icon(
                                    onPressed: () async {
                                      final result = await pushFast(
                                        context,
                                        const CreatePurchasePage(),
                                        ms: 100,
                                        useRootNavigator: true,
                                      );
                                      if (result == true) {
                                        final provider =
                                            Provider.of<PurchaseListProvider>(
                                              context,
                                              listen: false,
                                            );
                                        provider.fetchPurchaseList(
                                          paymentStatus: "Paid",
                                        );
                                        provider.fetchPurchaseList(
                                          paymentStatus: "not paid",
                                        );
                                        provider.fetchPurchaseList(
                                          paymentStatus: "Partially paid",
                                        );
                                      }
                                    },
                                    icon: Image.asset(
                                      "assets/images/purplus.png",
                                      height: 13.h,
                                      width: 13.h,
                                      fit: BoxFit.contain,
                                    ),
                                    label: Text(
                                      "Create Purchase",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 8.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xff75985E),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                      ),
                                      padding: EdgeInsets.symmetric(
                                        vertical: 10.h,
                                        horizontal: 16.w,
                                      ),
                                      elevation: 0,
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : Padding(
                              padding: EdgeInsets.fromLTRB(0.w, 0, 72.w, 25.h),
                              child: Container(
                                decoration: BoxDecoration(
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x5975985E),
                                      offset: Offset(0, 4),
                                      blurRadius: 30,
                                      spreadRadius: 0,
                                    ),
                                  ],
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: ElevatedButton.icon(
                                  onPressed: () async {
                                    final result = await pushFast(
                                      context,
                                      const CreatePurchasePage(),
                                      ms: 100,
                                      useRootNavigator: true,
                                    );
                                    if (result == true) {
                                      final provider =
                                          Provider.of<PurchaseListProvider>(
                                            context,
                                            listen: false,
                                          );
                                      provider.fetchPurchaseList(
                                        paymentStatus: "Paid",
                                      );
                                      provider.fetchPurchaseList(
                                        paymentStatus: "not paid",
                                      );
                                      provider.fetchPurchaseList(
                                        paymentStatus: "Partially paid",
                                      );
                                    }
                                  },
                                  icon: Image.asset(
                                    "assets/images/purplus.png",
                                    height: 17.h,
                                    width: 17.h,
                                    fit: BoxFit.contain,
                                  ),
                                  label: Text(
                                    "Create Purchase",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xff75985E),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8.r),
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      vertical: 10.h,
                                      horizontal: 14.w,
                                    ),
                                    elevation: 0,
                                  ),
                                ),
                              ),
                            )
                    : null,
              ),
            );
          },
        );
      },
    );
  }

  Future<Map<String, dynamic>?> showSortBySheet(
    BuildContext context, {
    String? currentSortBy,
    bool? currentAscending,
    bool isFilterApplied = false,
  }) async {
    String selectedSort = currentSortBy ?? 'Vendor Name';
    bool isAscending = currentAscending ?? true;

    return await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            String getSortLabel(String title) {
              if (title == "Vendor Name") {
                return isAscending ? "A to Z" : "Z to A";
              } else {
                return isAscending ? "Old to New" : "New to Old";
              }
            }

            Widget buildSortOption(String title) {
              final isTablet = ScreenUtil().screenWidth > 600;
              bool isSelected = selectedSort == title;
              return InkWell(
                onTap: () {
                  setState(() {
                    if (selectedSort == title) {
                      isAscending = !isAscending;
                    } else {
                      selectedSort = title;
                      isAscending = true;
                    }
                  });
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    vertical: 6.h,
                    horizontal: 12.w,
                  ),
                  decoration: BoxDecoration(
                    border: isSelected
                        ? Border.all(
                            color: const Color(0xff75985E),
                            width: isTablet ? 0.7.sp : 1.5.w,
                          )
                        : null,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 14.sp,
                          color: Colors.black,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      if (isSelected)
                        Row(
                          children: [
                            Text(
                              getSortLabel(title),
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 14.sp,
                                color: const Color(0xff90929E),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Icon(
                              isAscending
                                  ? Icons.arrow_upward
                                  : Icons.arrow_downward,
                              color: const Color(0xff75985E),
                              size: isTablet ? 12.sp : 15.sp,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            }

            final isTablet = ScreenUtil().screenWidth > 600;
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(10.r)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 10.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  "assets/images/sort1.png",
                                  height: isTablet ? 15.h : 20.h,
                                  width: isTablet ? 15.w : 20.w,
                                  fit: BoxFit.contain,
                                  color: Colors.black,
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  "Sort By",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 15.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            GestureDetector(
                              onTap: () =>
                                  Navigator.pop(context, {'reset': true}),
                              child: Image.asset(
                                'assets/images/close.png',
                                width: isTablet ? 16.w : 21.w,
                                height: isTablet ? 16.h : 21.h,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 18.h),
                        buildSortOption("Vendor Name"),
                        buildSortOption("Date"),
                        buildSortOption("Due Date"),
                        buildSortOption("Balanced Due"),
                        buildSortOption("Expense Amount"),
                        buildSortOption("Created Time"),
                        buildSortOption("Last Modified Time"),
                        SizedBox(height: 7.h),
                      ],
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 6,
                          offset: Offset(0, -2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Selected Sorting",
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                "$selectedSort (${getSortLabel(selectedSort)})",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 12.w),
                        SizedBox(
                          height: isTablet ? 29.h : 34.h,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isFilterApplied
                                  ? const Color(0xffE4E4E4)
                                  : const Color(0xff75985E),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                              elevation: 0,
                              padding: EdgeInsets.symmetric(
                                horizontal: isTablet ? 24.w : 30.w,
                              ),
                            ),
                            onPressed: () {
                              if (isFilterApplied) {
                                Navigator.pop(context, {'reset': true});
                              } else {
                                Navigator.pop(context, {
                                  'sortBy': selectedSort,
                                  'ascending': isAscending,
                                });
                              }
                            },
                            child: Text(
                              isFilterApplied
                                  ? "Cancel Filter"
                                  : "Apply Filter",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 15.sp,
                                fontWeight: FontWeight.w500,
                                color: isFilterApplied
                                    ? Colors.black
                                    : Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

Widget _emptyStateWidget(String message) {
  final isTablet = ScreenUtil().screenWidth > 600;
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          'assets/images/nopurchase.png',
          width: 200.w,
          height: 150.h,
        ),
        SizedBox(height: 12.h),
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 14.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          'This is where you ll see a list of all your Purchase. Get started by adding your first one.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 14.sp,
            color: const Color(0xff606A77),
            height: 1.4,
          ),
        ),
      ],
    ),
  );
}
