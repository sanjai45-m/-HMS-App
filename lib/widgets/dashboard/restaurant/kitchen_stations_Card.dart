import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class KitchenStationsCard extends StatefulWidget {
  final bool isTablet;
  const KitchenStationsCard({super.key, required this.isTablet});

  @override
  State<KitchenStationsCard> createState() => _KitchenStationsCardState();
}

class _KitchenStationsCardState extends State<KitchenStationsCard> {
  final List<String> _periods = ['Yearly', 'Monthly', 'Weekly', 'Daily'];
  String _selectedPeriod = 'Yearly';

  // sample data per period. each entry is list of {name, orders, imageUrl}
  final Map<String, List<Map<String, dynamic>>> _dataForPeriod = {
    'Yearly': [
      {'name': 'Indian Kitchen', 'orders': 3, 'image': null},
      {'name': 'Italian Kitchen', 'orders': 5, 'image': null},
      {'name': 'Mexican Kitchen', 'orders': 2, 'image': null},
      {'name': 'Chinese Kitchen', 'orders': 4, 'image': null},
      {'name': 'Dessert Kitchen', 'orders': 4, 'image': null},
    ],
    'Monthly': [
      {'name': 'Indian Kitchen', 'orders': 1, 'image': null},
      {'name': 'Italian Kitchen', 'orders': 2, 'image': null},
      {'name': 'Mexican Kitchen', 'orders': 1, 'image': null},
      {'name': 'Chinese Kitchen', 'orders': 3, 'image': null},
    ],
    'Weekly': [
      {'name': 'Indian Kitchen', 'orders': 0, 'image': null},
      {'name': 'Italian Kitchen', 'orders': 1, 'image': null},
      {'name': 'Mexican Kitchen', 'orders': 0, 'image': null},
    ],
    'Daily': [
      {'name': 'Indian Kitchen', 'orders': 0, 'image': null},
      {'name': 'Italian Kitchen', 'orders': 0, 'image': null},
    ],
  };

  List<Map<String, dynamic>> get _currentList =>
      _dataForPeriod[_selectedPeriod] ?? [];

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final double titleSize = widget.isTablet ? 10.sp : 16.sp;
    final double labelSize = widget.isTablet ? 8.sp : 13.sp;
    final double badgeSize = widget.isTablet ? 8.sp : 12.sp;
    final double avatarSize = widget.isTablet ? 30.r : 30.r;
    final double innerPadding = widget.isTablet ? 12.w : 14.w;

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Kitchen Stations',
                style: TextStyle(
                  fontSize: titleSize,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              // period dropdown styled like a pill
              Container(
                height: isTablet ? 25.h:35.h,
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5.r),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedPeriod,
                    items: _periods
                        .map(
                          (p) => DropdownMenuItem<String>(
                        value: p,
                        child: Text(
                          p,
                          style: TextStyle(
                            fontSize: labelSize,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    )
                        .toList(),
                    onChanged: (val) {
                      if (val == null) return;
                      setState(() {
                        _selectedPeriod = val;
                      });
                    },
                    icon: Icon(
                      Icons.keyboard_arrow_down,
                      size: widget.isTablet ? 14.r : 20.r,
                      color: Colors.black54,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          // list
          ConstrainedBox(
            // limit height so it looks like the UI example; adjust as needed
            constraints: const BoxConstraints(maxHeight: 320),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: _currentList.length,
              separatorBuilder: (_, __) => SizedBox(height: 8.h),
              itemBuilder: (context, index) {
                final item = _currentList[index];
                return _KitchenStationRow(
                  name: item['name'] as String,
                  orders: item['orders'] as int,
                  avatarSize: avatarSize,
                  labelSize: labelSize,
                  badgeSize: badgeSize,
                  innerPadding: innerPadding,
                  imageUrl: item['image'] as String?,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _KitchenStationRow extends StatelessWidget {
  final String name;
  final int orders;
  final double avatarSize;
  final double labelSize;
  final double badgeSize;
  final double innerPadding;
  final String? imageUrl;

  const _KitchenStationRow({
    Key? key,
    required this.name,
    required this.orders,
    required this.avatarSize,
    required this.labelSize,
    required this.badgeSize,
    required this.innerPadding,
    this.imageUrl,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: innerPadding, vertical: 5.h),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(5.r),
      ),
      child: Row(
        children: [
          // image avatar (use provided imageUrl or fallback placeholder)
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: Container(
              width: avatarSize,
              height: avatarSize,
              child: imageUrl != null
                  ? Image.network(imageUrl!, fit: BoxFit.cover)
                  : Image.asset('assets/images/kitchen.png',
                      width: avatarSize * 0.5, height: avatarSize * 0.5),
            ),
          ),
          SizedBox(width: 12.w),
          // name
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                fontSize: labelSize,
                color: const Color(0xFF818792),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          // orders badge
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5.r),
            ),

            child: Text(
              '$orders Orders',
              style: TextStyle(
                fontSize: badgeSize,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
