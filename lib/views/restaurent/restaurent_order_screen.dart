import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/views/restaurent/order_details_screen.dart';
import 'package:provider/provider.dart';

import '../../core/utils/helpers.dart';
import '../../core/utils/navigation_helper.dart';
import '../../core/utils/permission_helper.dart';
import '../../models/foodOrder/getall_orders_model.dart';
import '../../providers/cart/cart_provider.dart';
import '../../providers/food/best_selling_food_provider.dart';
import '../../providers/foodOrder/getall_order_provider.dart';
import '../../providers/food_category/food_category_provider.dart';
import '../../providers/restaurant/restaurant_details_provider.dart';
import '../../widgets/custom/custom_navbar.dart';
import '../dashboard/dashboard_screen.dart';
import '../housekeeping/new_housekeeping_screen.dart';
import '../menu/menu_screen.dart';
import '../reservation_management/latest_reservation/latest_reservation_list_screen.dart';
import 'create_restaurent_order_screen.dart';

class RestaurantOrdersScreen extends StatefulWidget {
  final bool isFromCreate;
  final bool isFromNavbar;
  final int? selectedBookingRoomMapId;

  const RestaurantOrdersScreen({
    super.key,
    this.selectedBookingRoomMapId,
    this.isFromCreate = false,
    this.isFromNavbar = false,
  });

  @override
  State<RestaurantOrdersScreen> createState() => _RestaurantOrdersScreenState();
}

class _RestaurantOrdersScreenState extends State<RestaurantOrdersScreen>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 2;
  late TabController _tabController;
  String _searchQuery = '';
  DateTime _selectedDate = DateTime.now();
  bool _isSearching = false;
  DateTime? _lastBackPressed;
  bool _canCreate = false;
  String _role = '';

  @override
  void initState() {
    super.initState();
    _loadRole();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GetAllOrdersProvider>().fetchAllOrders();
    });
    _loadPermissions();
  }

  Future<void> _loadRole() async {
    final storage = FlutterSecureStorage();
    final savedRole = await storage.read(key: 'role') ?? '';
    setState(() {
      _role = savedRole.trim().toLowerCase().replaceAll(' ', '');
    });
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("restaurantorder");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
    });
  }

  Future<bool> _handleRootBack() async {
    final now = DateTime.now();

    if (_lastBackPressed == null ||
        now.difference(_lastBackPressed!) > const Duration(seconds: 2)) {
      _lastBackPressed = now;

      ScaffoldMessenger.of(context).removeCurrentSnackBar();
      ToastService.showError(context, "Press again to exit the app");

      return false;
    }
    try {
      await SystemNavigator.pop();
    } catch (_) {}
    return true;
  }

  List<OrderList> _filterOrders(List<OrderList> orders, String query) {
    if (query.isEmpty) return orders;

    return orders.where((order) {
      final roomLower = order.roomNo.toLowerCase();
      final guestLower = order.guestName.toLowerCase();
      final orderNoLower = order.orderNo.toLowerCase();
      final queryLower = query.toLowerCase();

      return roomLower.contains(queryLower) ||
          guestLower.contains(queryLower) ||
          orderNoLower.contains(queryLower);
    }).toList();
  }

  List<OrderList> _getOrdersByStatus(List<OrderList> orders, int statusId) {
    return orders.where((order) => order.orderStatusId == statusId).toList();
  }

  String _getStatusCount(List<OrderList> orders, int statusId) {
    final count = orders
        .where((order) => order.orderStatusId == statusId)
        .length;
    return count.toString().padLeft(2, '0');
  }

  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    final textScale = MediaQuery.of(context).textScaleFactor;

    return PopScope(
      canPop: widget.isFromCreate,
      onPopInvoked: (didPop) async {
        if (widget.isFromCreate) {
          await handleBackAction(context, BackAction.pop);
        }
        if (!didPop) {
          Navigator.popUntil(context, (route) => route.isFirst);
          await NavigationHelpers.navigateToDashboardByRole(context);
        }
      },
      child: Scaffold(
        backgroundColor: Color(0xFFF6F6F6),
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(120.h),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF75985E), Color(0xFF567A3F)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            padding: EdgeInsets.only(
              top: isTablet ? 52.h : 48.h,
              left: 12.w,
              right: 12.w,
              bottom: isTablet ? 4.h : 0,
            ),
            child: Row(
              children: [
                SizedBox(width: 5.w),
                IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: widget.isFromNavbar
                      ? () {
                          pushFast(
                            context,
                            MenuScreen(),
                            ms: 100,
                            useRootNavigator: true,
                          );
                        }
                      : () {
                          if (widget.isFromCreate) {
                            Navigator.pop(context);
                          } else {
                            pushFast(context, const DashboardScreen(), ms: 100);
                          }
                        },
                  icon: widget.isFromNavbar
                      ? Image.asset(
                          "assets/images/menu.png",
                          width: isTablet ? 20.w : 34.w,
                          height: isTablet ? 20.w : 34.w,
                          fit: BoxFit.contain,
                        )
                      : Image.asset(
                          'assets/images/white_back_button.png',
                          width: isTablet ? 20.w : 28.w,
                          height: isTablet ? 20.h : 28.h,
                        ),
                ),
                Expanded(
                  child: Text(
                    'Restaurant Orders',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isTablet ? 8.sp : 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(width: isTablet ? 20.w : 34.w),
                SizedBox(width: 5.w),
                // IconButton(
                //   onPressed: () {
                //    // pushFast(context, const BillSummaryScreen(), ms: 100);
                //   },
                //   icon: Image.asset(
                //     'assets/images/helper.png',
                //     width: isTablet ? 24.w : 33.w,
                //     height: isTablet ? 24.h : 33.h,
                //   ),
                // ),
              ],
            ),
          ),
        ),

        bottomNavigationBar: widget.isFromCreate
            ? null
            : (_role == 'superadmin' || _role == 'supervisor'
                  ? CustomBottomNavbar(
                      currentIndex: 2,
                      onItemSelected: (int index) {
                        switch (index) {
                          case 0:
                            if (ModalRoute.of(context)?.settings.name !=
                                '/dashboard') {
                              pushAndRemoveUntilFast(
                                context,
                                DashboardScreen(),
                                (route) => false,
                                ms: 100,
                              );
                            }
                            break;
                          case 1:
                            if (ModalRoute.of(context)?.settings.name !=
                                '/reservations') {
                              pushAndRemoveUntilFast(
                                context,
                                LatestReservationListScreen(isFromNavbar: true),
                                (route) => false,
                                ms: 100,
                              );
                            }
                            break;
                          case 2:
                            if (ModalRoute.of(context)?.settings.name !=
                                '/restaurant') {
                              pushAndRemoveUntilFast(
                                context,
                                RestaurantOrdersScreen(isFromNavbar: true),
                                (route) => false,
                                ms: 100,
                              );
                            }
                            break;
                          case 3:
                            if (ModalRoute.of(context)?.settings.name !=
                                '/housekeeping') {
                              pushAndRemoveUntilFast(
                                context,
                                NewHousekeepingScreen(showBackButton: false),
                                (route) => false,
                                ms: 100,
                              );
                            }
                            break;
                        }
                      },
                    )
                  : null),
        body: Consumer<GetAllOrdersProvider>(
          builder: (context, ordersProvider, child) {
            final orders = ordersProvider.orders?.orderList ?? [];
            final filteredOrders = _filterOrders(orders, _searchQuery);

            const pendingStatusId = 1;
            const preparingStatusId = 2;
            const deliveredStatusId = 3;
            const cancelledStatusId = 4;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Section
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 8.h,
                  ),
                  color: Colors.white,
                  child: Column(
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder:
                            (Widget child, Animation<double> animation) {
                              return FadeTransition(
                                opacity: animation,
                                child: SizeTransition(
                                  sizeFactor: animation,
                                  axis: Axis.horizontal,
                                  axisAlignment: -1.0,
                                  child: child,
                                ),
                              );
                            },
                        child: _isSearching
                            ? Column(
                                children: [
                                  TextField(
                                    key: const ValueKey('search_field'),
                                    onChanged: (value) {
                                      setState(() {
                                        _searchQuery = value;
                                      });
                                    },
                                    decoration: InputDecoration(
                                      isDense: true,
                                      hintText: 'Search room or guest...',
                                      hintStyle: TextStyle(
                                        fontSize: isTablet ? 8.sp : 14.sp,
                                      ),
                                      prefixIcon: Icon(
                                        Icons.search,
                                        size: isTablet ? 18.sp : 24.sp,
                                      ),
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          Icons.close,
                                          size: isTablet ? 18.sp : 24.sp,
                                        ),
                                        onPressed: _toggleSearch,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                        borderSide: BorderSide(
                                          color: Color(0xFFEAECF0),
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                        borderSide: BorderSide(
                                          color: Color(0xFFEAECF0),
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                        borderSide: BorderSide(
                                          color: Theme.of(context).primaryColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Row(
                                key: const ValueKey('header_title'),
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: _buildHeaderTitle(ordersProvider),
                                  ),
                                  InkWell(
                                    onTap: _toggleSearch,
                                    child: Image.asset(
                                      "assets/images/search_icons.png",
                                      width: isTablet ? 32.w : 42.w,
                                      height: isTablet ? 22.h : 28.h,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),

                // TabBar for order statuses
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        spreadRadius: 1.r,
                        blurRadius: 3.r,
                        offset: Offset(0, 2.h),
                      ),
                    ],
                  ),
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: !isTablet,
                    tabAlignment: isTablet
                        ? TabAlignment.fill
                        : TabAlignment.start,
                    labelColor: Colors.black,
                    unselectedLabelColor: Colors.black,
                    indicator: const UnderlineTabIndicator(
                      borderSide: BorderSide(
                        color: Color(0xFFE37515),
                        width: 2.5,
                      ),
                    ),
                    dividerColor: Colors.transparent,
                    indicatorColor: const Color(0xFFE37515),
                    indicatorWeight: 2.5,
                    tabs: [
                      _buildTab(
                        "Pending",
                        _getStatusCount(filteredOrders, pendingStatusId),
                        const Color(0xFFE37515),
                      ),
                      _buildTab(
                        "Preparing",
                        _getStatusCount(filteredOrders, preparingStatusId),
                        const Color(0xFF2263ED),
                      ),
                      _buildTab(
                        "Delivered",
                        _getStatusCount(filteredOrders, deliveredStatusId),
                        const Color(0xFF14BA6D),
                      ),
                      _buildTab(
                        "Cancelled",
                        _getStatusCount(filteredOrders, cancelledStatusId),
                        const Color(0xFFF83636),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 10.h),

                // TabBarView
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      // Pending Orders
                      _buildOrderListByStatus(filteredOrders, pendingStatusId),

                      // Preparing Orders
                      _buildOrderListByStatus(
                        filteredOrders,
                        preparingStatusId,
                      ),

                      // Delivered Orders
                      _buildOrderListByStatus(
                        filteredOrders,
                        deliveredStatusId,
                      ),

                      // Cancelled Orders
                      _buildOrderListByStatus(
                        filteredOrders,
                        cancelledStatusId,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        floatingActionButton: (widget.isFromCreate || !_canCreate)
            ? null
            : FloatingActionButton(
                onPressed: () async {
                  final cartprovider = Provider.of<CartProvider>(
                    context,
                    listen: false,
                  );
                  cartprovider.clearCart();
                  await _loadDataBeforeNavigation(context);
                  pushFast(
                    context,
                    CreateRestaurantOrderScreen(
                      isfromnavbar: widget.isFromNavbar,
                    ),
                    ms: 100,
                  );
                },
                backgroundColor: const Color(0xFF75985E),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25.r),
                ),
                child: const Icon(Icons.add, color: Colors.white),
              ),
      ),
    );
  }

  Future<void> _loadDataBeforeNavigation(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );

    try {
      final foodCategoryProvider = Provider.of<FoodCategoryProvider>(
        context,
        listen: false,
      );
      foodCategoryProvider.clearFilters();
      await foodCategoryProvider.fetchAllFoodCategories();

      final restaurantProvider = Provider.of<RestaurantDetailsProvider>(
        context,
        listen: false,
      );
      final bestSellingProvider = Provider.of<BestSellingFoodProvider>(
        context,
        listen: false,
      );

      restaurantProvider.fetchAllRestaurantDetails();
      await bestSellingProvider.fetchBestSellingFoodItems();

      // Close loading dialog
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      // Close loading dialog on error
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load data: $e'),
          backgroundColor: Colors.red,
        ),
      );

      // Re-throw to prevent navigation
      throw e;
    }
  }

  Widget _buildTab(String title, String count, Color color) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Tab(
      child: Row(
        mainAxisAlignment: isTablet
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: isTablet ? 8.sp : 11.sp,
            ),
          ),
          SizedBox(width: isTablet ? 12.w : 8.w),
          CircleAvatar(
            radius: isTablet ? 8.r : 10.r,
            backgroundColor: color.withOpacity(0.9),
            child: Text(
              count,
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 9.sp,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderListByStatus(List<OrderList> orders, int statusId) {
    final filteredOrders = _getOrdersByStatus(orders, statusId);
    bool isTablet = ScreenUtil().screenWidth > 600;

    if (filteredOrders.isEmpty) {
      return Center(
        child: Text(
          "No orders in '${_getStatusName(statusId)}'",
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: Colors.grey,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      itemCount: filteredOrders.length,
      itemBuilder: (context, index) {
        final order = filteredOrders[index];
        return _orderCard(order);
      },
    );
  }

  String _getStatusName(int statusId) {
    switch (statusId) {
      case 1:
        return 'Pending';
      case 2:
        return 'Preparing';
      case 3:
        return 'Delivered';
      case 4:
        return 'Cancelled';
      default:
        return 'Unknown';
    }
  }

  // ---------------- Order Card Widget ----------------
  Widget _orderCard(OrderList order) {
    final primaryFoodItem = order.foodDetails.isNotEmpty
        ? order.foodDetails.first
        : null;

    final extraItemsCount = order.foodDetails.length > 1
        ? order.foodDetails.length - 1
        : 0;
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OrderDetailsScreen(
              order: order,
              selectedBookingRoomMapId: widget.selectedBookingRoomMapId,
            ),
          ),
        );
      },
      child: Card(
        color: Colors.white,
        elevation: 0.8,
        margin: EdgeInsets.only(bottom: 8.h),
        shadowColor: Colors.black.withOpacity(0.1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.r)),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5.r),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 1.r,
                blurRadius: 4.r,
                offset: Offset(0, 2.h),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 11.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Room and Price
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      order.roomNo.isNotEmpty
                          ? "Room Number: ${order.roomNo}"
                          : "Table: ${order.tableNo}",
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: isTablet ? 8.sp : 12.sp,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      "₹${order.totalPrice.toStringAsFixed(2)}",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: isTablet ? 7.sp : 11.sp,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),

                // Order ID and Date
                Row(
                  children: [
                    Image.asset(
                      'assets/images/order_id.png',
                      width: isTablet ? 10.w : 15.w,
                      height: isTablet ? 10.h : 15.h,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      "Order ID: ${order.orderNo}",
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 10.sp,
                        color: Color(0xFF535665),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Image.asset(
                      'assets/images/order_date.png',
                      width: isTablet ? 10.w : 15.w,
                      height: isTablet ? 10.h : 15.h,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      "Date & Time: ${_formatDate(order.createdDate)}",
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 10.sp,
                        color: Color(0xFF535665),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                dottedSeparator(),
                SizedBox(height: 8.h),

                // Food Items
                if (primaryFoodItem != null) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.asset(
                        'assets/images/verified.png',
                        width: isTablet ? 9.w : 12.w,
                        height: isTablet ? 9.h : 12.h,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          "${primaryFoodItem.foodName} (x${primaryFoodItem.quantity})",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 11.sp,
                            color: Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (extraItemsCount > 0) ...[
                    SizedBox(height: 4.h),
                    Padding(
                      padding: EdgeInsets.only(left: 20.w),
                      child: Text(
                        "+${extraItemsCount} more items",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 11.sp,
                          color: Color(0xFFF36D27),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ] else ...[
                  Text(
                    "No items in order",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 11.sp,
                      color: Colors.grey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- Helper Methods ----------------
  String _formatDate(String dateString) {
    try {
      final dateTime = DateTime.parse(dateString);
      return "${dateTime.day}/${dateTime.month}/${dateTime.year} | ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}";
    } catch (e) {
      return dateString;
    }
  }

  Widget _buildHeaderTitle(GetAllOrdersProvider provider) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(
          'Order List',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: isTablet ? 8.sp : 13.sp,
          ),
        ),
        Text(
          'Real-time Kitchen and Restaurant Order',
          style: TextStyle(
            color: const Color(0xFF737373),
            fontSize: isTablet ? 7.sp : 11.sp,
          ),
        ),
      ],
    );
  }

  Widget dottedSeparator() {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 3.0;
        const dashHeight = 1.0;
        final dashCount = (boxWidth / (2 * dashWidth)).floor();
        return Flex(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          direction: Axis.horizontal,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: dashHeight,
              child: DecoratedBox(
                decoration: BoxDecoration(color: Colors.grey.shade400),
              ),
            );
          }),
        );
      },
    );
  }
}

Widget _buildHeaderTitle() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisAlignment: MainAxisAlignment.start,
    children: [
      Text(
        'Order List',
        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.sp),
      ),
      Text(
        'Real-time Kitchen and Restaurant Order',
        style: TextStyle(color: const Color(0xFF737373), fontSize: 11.sp),
      ),
    ],
  );
}
