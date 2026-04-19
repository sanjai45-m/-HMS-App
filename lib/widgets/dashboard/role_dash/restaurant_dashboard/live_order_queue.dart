import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../../models/dashboard/restaurant_dashboard_model.dart';
import '../../../../views/reservation_management/reservation_details_screen.dart';

class LiveOrderQueueCard extends StatelessWidget {
  final bool isTablet;
  final List<LiveOrderQueue> liveOrders;
  final VoidCallback? onViewAllTap;

  const LiveOrderQueueCard({
    super.key,
    required this.isTablet,
    required this.liveOrders,
    this.onViewAllTap,
  });

  @override
  Widget build(BuildContext context) {
    final orders = liveOrders;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Live Order Queue",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              GestureDetector(
                onTap: onViewAllTap,
                child: Text(
                  "View All",
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 11.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF000000),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Divider(height: 1.h, thickness: 1.h, color: const Color(0xFFF4F5F4)),
          SizedBox(height: 8.h),
          if (orders.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: Text(
                  'No live orders',
                  style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp, color: Colors.black54),
                ),
              ),
            )
          else
            Column(
              children: List.generate(
                orders.length,
                    (index) {
                  final o = orders[index];
                  return Padding(
                    padding: EdgeInsets.only(
                        bottom: index == orders.length - 1 ? 0 : 10.h),
                    child: _buildOrderCardFromModel(o, isTablet),
                  );
                },
              ),
            )
        ],
      ),
    );
  }

  Widget _buildOrderCardFromModel(LiveOrderQueue o, bool isTablet) {
    final roomNumber = o.roomNo.isNotEmpty ? o.roomNo : '-';
    final orderId = o.orderNo.isNotEmpty ? o.orderNo : '#${o.orderId}';
    final total = o.totalAmount == o.totalAmount.roundToDouble()
        ? '₹${o.totalAmount.toInt()}'
        : '₹${o.totalAmount.toStringAsFixed(2)}';
    final itemsCount = o.itemCount;
    final firstFood = o.foodDetails.isNotEmpty ? o.foodDetails.first : null;

    final itemName = firstFood?.foodName ?? "Item";
    final isVeg = firstFood?.isVeg ?? true;

    final dateTime = _formatCreatedDate(o.createdDate);

    final double progress =
    (itemsCount <= 0) ? 0.25 : (itemsCount.clamp(1, 5) / 5);
    final Color progressColor = const Color(0xFF2F80ED);

    final statusLabel = 'Placed';
    final statusColor = const Color(0xFFE5F0FF);
    final statusTextColor = const Color(0xFF2F80ED);

    final orderItem = OrderItem(
      roomNumber: roomNumber,
      orderId: orderId,
      dateTime: dateTime,
      total: total,
      itemName: itemName,
      itemsCount: itemsCount,
      statusLabel: statusLabel,
      statusColor: statusColor,
      statusTextColor: statusTextColor,
      progress: progress,
      progressColor: progressColor,
    );

    return _buildOrderCard(orderItem, isTablet, isVeg);
  }

  String _formatCreatedDate(String createdDate) {
    try {
      final dt = DateTime.parse(createdDate).toLocal();
      return DateFormat('MMM d, yyyy | h:mm a').format(dt);
    } catch (_) {
      return createdDate;
    }
  }

  Widget _buildOrderCard(OrderItem item, bool isTablet, bool isVeg) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 4),
            blurRadius: 24,
            color: const Color(0xFF101828).withOpacity(0.1),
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
                "Room Number : ${item.roomNumber}",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                item.total,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Image.asset('assets/images/order_id.png',
                  width: 15.w, height: 15.h),
              SizedBox(width: 8.w),
              SizedBox(width: 4.w),
              Text("Order ID: ${item.orderId}",
                  style: TextStyle(
                      fontSize: isTablet ? 7.sp : 11.sp,
                      color: const Color(0xFF6E6E6E))),
            ],
          ),
          SizedBox(height: 4.h),
          Row(
            children: [
              Image.asset('assets/images/order_date.png',
                  width: 15.w, height: 15.h),
              SizedBox(width: 8.w),
              Text("Date & Time: ${item.dateTime}",
                  style: TextStyle(
                      fontSize: isTablet ? 7.sp : 11.sp,
                      color: const Color(0xFF6E6E6E))),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10.r),
                  child: SizedBox(
                    height: 7.h,
                    child: AnimatedProgressBar(
                        progress: item.progress,
                        progressColor: item.progressColor,
                        height: 7.h),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              _buildGradientStatusContainer(item, isTablet),
            ],
          ),
          SizedBox(height: 8.h),
          dottedSeparator(),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Image.asset(
                      isVeg
                          ? 'assets/images/verified.png'
                          : 'assets/images/nonveg.png',
                      width: 12.w,
                      height: 12.h,
                    ),
                    SizedBox(width: 4.w),
                    Flexible(
                        child: Text(item.itemName,
                            style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                color: const Color(0xFF1C1C1C)))),
                  ],
                ),
              ),
              Text("+ ${item.itemsCount} items",
                  style: TextStyle(
                      fontSize: isTablet ? 7.sp : 11.sp,
                      color: const Color(0xFFFF7A00),
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGradientStatusContainer(OrderItem item, bool isTablet) {
    final gradient = _getStatusGradient(item.statusLabel);
    return Container(
      padding: EdgeInsets.all(1.w),
      decoration: BoxDecoration(
          gradient: gradient, borderRadius: BorderRadius.circular(7.r)),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
        decoration: BoxDecoration(
            color: item.statusColor, borderRadius: BorderRadius.circular(7.r)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/timer.png',
                width: 12.w, height: 12.h, color: item.statusTextColor),
            SizedBox(width: 4.w),
            Text(item.statusLabel,
                style: TextStyle(
                    fontSize: isTablet ? 7.sp : 10.sp,
                    color: item.statusTextColor,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  LinearGradient _getStatusGradient(String statusLabel) {
    if (statusLabel.toLowerCase().contains('ready now')) {
      return const LinearGradient(
          colors: [Color(0xFFEB5569), Colors.white],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight);
    } else if (statusLabel.toLowerCase().contains('ready in ~10 mins')) {
      return const LinearGradient(
          colors: [Color(0xFF3C83F6), Colors.white],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight);
    } else if (statusLabel.toLowerCase().contains('ready in ~8 mins')) {
      return const LinearGradient(
          colors: [Color(0xFFEB9C25), Colors.white],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight);
    } else if (statusLabel.toLowerCase().contains('ready in ~15 mins')) {
      return const LinearGradient(
          colors: [Color(0xFF1FA155), Colors.white],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight);
    } else {
      return const LinearGradient(
          colors: [Colors.grey, Colors.white],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight);
    }
  }

  Widget dottedSeparator() {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return Row(
          children: List.generate(
            (constraints.maxWidth / 4).floor(),
                (index) => Expanded(
              child: Container(
                height: 1.h,
                color: index % 2 == 0
                    ? const Color(0xFFE0E0E0)
                    : Colors.transparent,
              ),
            ),
          ),
        );
      },
    );
  }
}

class OrderItem {
  final String roomNumber;
  final String orderId;
  final String dateTime;
  final String total;
  final String itemName;
  final int itemsCount;
  final String statusLabel;
  final Color statusColor;
  final Color statusTextColor;
  final double progress;
  final Color progressColor;

  OrderItem({
    required this.roomNumber,
    required this.orderId,
    required this.dateTime,
    required this.total,
    required this.itemName,
    required this.itemsCount,
    required this.statusLabel,
    required this.statusColor,
    required this.statusTextColor,
    required this.progress,
    required this.progressColor,
  });
}

class AnimatedProgressBar extends StatefulWidget {
  final double progress;
  final Color progressColor;
  final double height;

  const AnimatedProgressBar({
    super.key,
    required this.progress,
    required this.progressColor,
    required this.height,
  });

  @override
  State<AnimatedProgressBar> createState() => _AnimatedProgressBarState();
}

class _AnimatedProgressBarState extends State<AnimatedProgressBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 0.0,
      end: widget.progress,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _controller.forward();
  }

  @override
  void didUpdateWidget(AnimatedProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      _controller.reset();
      _animation = Tween<double>(
        begin: 0.0,
        end: widget.progress,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ));
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Stack(
          children: [
            // Background
            Container(
              width: double.infinity,
              height: widget.height,
              decoration: BoxDecoration(
                color: const Color(0xFFEAEAEA),
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            // Animated Progress
            Container(
              width:
              (MediaQuery.of(context).size.width * 0.7) * _animation.value,
              height: widget.height,
              decoration: BoxDecoration(
                color: widget.progressColor,
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
          ],
        );
      },
    );
  }
}