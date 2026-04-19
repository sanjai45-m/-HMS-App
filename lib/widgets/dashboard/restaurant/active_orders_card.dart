import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ActiveOrdersSection extends StatelessWidget {
  const ActiveOrdersSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final List<Map<String, dynamic>> orders = [
      {
        'name': 'Kitchen Name',
        'id': '#0005',
        'type': 'Dine-in',
        'typeColor': const Color(0xFFFFE8D2),
        'time': '12 min',
        'items': 'Butter Chicken x2',
        'status': 'In- Kitchen',
        'statusColor': const Color(0xFF00A86B),
      },
      {
        'name': 'Cafe Aroma',
        'id': '#0006',
        'type': 'Takeaway',
        'typeColor': const Color(0xFFE3E6FF),
        'time': '10 min',
        'items': 'Cappuccino x3',
        'status': 'In- Cafe',
        'statusColor': const Color(0xFF00A86B),
      },
      {
        'name': 'Pasta Paradise',
        'id': '#0007',
        'type': 'Takeaway',
        'typeColor': const Color(0xFFE3E6FF),
        'time': '15 min',
        'items': 'Fettuccine Alfredo x1',
        'status': 'On- Table',
        'statusColor': const Color(0xFF00A86B),
      },
      {
        'name': 'Sushi Stop',
        'id': '#0008',
        'type': 'Dine-in',
        'typeColor': const Color(0xFFFFE8D2),
        'time': '20 min',
        'items': 'California Roll x4',
        'status': 'Room Service',
        'statusColor': const Color(0xFF00A86B),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Section
        Container(
          color: Colors.white,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 2.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Active Orders',
                style: TextStyle(
                  fontSize:isTablet ? 8.sp: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              Text(
                'View All',
                style: TextStyle(
                  fontSize: isTablet ? 8.sp:13.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF00A86B),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 10.h),

        // Orders List
        Container(
            color: const Color(0xFFF9F9F9),
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: orders.length,
            separatorBuilder: (_, __) => SizedBox(height: 6.h),
            itemBuilder: (context, index) {
              final Map<String, dynamic> order = orders[index];

              return Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0x12000000),
                      blurRadius: 32,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Row: Restaurant + ID + Type + Time
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                height: isTablet ? 20.h:28.h,
                                width: isTablet ? 20.w:28.w,
                                child: Image.asset(
                                  'assets/images/icon6.png',
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    order['name'] as String,
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp:14.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                  Text(
                                    order['id'] as String,
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp:12.sp,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFFFF5B09),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            if (order['type'] == 'Dine-in')
                              // Gradient Border Container
                              Container(
                                padding: const EdgeInsets.all(1), // Border width
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5.r),
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFE05C1A), Colors.white],
                                  ),
                                ),
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFDEDDF),
                                    borderRadius: BorderRadius.circular(4.r),
                                  ),
                                  child: Row(
                                    children: [
                                      Image.asset(
                                        'assets/images/icon7.png',
                                        height: isTablet ? 8.h:12.h,
                                        width: isTablet ? 8.w:12.w,
                                      ),
                                      SizedBox(width: 2.w),
                                      Text(
                                        order['type'] as String,
                                        style: TextStyle(
                                      color: (order['type'] == 'Dine-in')
                                          ? const Color(0xFFFF7A00)
                                          : (order['type'] == 'Takeaway')
                                              ? const Color(0xFFDFE5FD)
                                              : Colors
                                                  .black,
                                      fontSize: isTablet ? 5.sp:11.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            else
                              // Solid Color Container
                              Container( // This is the outer container for the border
                                padding: const EdgeInsets.all(1),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5.r),
                                  gradient: const LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [
                                      Color(0xFF475CB2),
                                      Colors.white,
                                    ],
                                  ),
                                ),
                                child: Container( // This is the inner container for the content
                                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE3E6FF), // Background color
                                    borderRadius: BorderRadius.circular(4.r),
                                  ),
                                  child: Row(
                                    children: [
                                      // Add your icon here, e.g., using Image.asset
                                      Image.asset('assets/images/icon8.png', height: 12.h, width: 12.w),
                                      SizedBox(width: 4.w),
                                      Text(
                                        order['type'] as String,
                                        style: TextStyle(
                                          color: const Color(0xFF475CB2),
                                          fontSize:isTablet ? 5.sp: 11.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            SizedBox(width: 6.w),
                            Container(
                              padding: const EdgeInsets.all(1),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5.r),
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFE05C1A), Colors.white],
                                ),
                              ),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 8.w, vertical: 3.h),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFDEDDF),
                                  borderRadius: BorderRadius.circular(4.r),
                                ),
                                child: Row(
                                  children: [
                                    Image.asset(
                                      'assets/images/icon7.png',
                                      height:isTablet ? 10.sp: 12.h,
                                      width: isTablet ? 10.sp:12.w,
                                    ),
                                    SizedBox(width: 3.w),
                                    Text(
                                      order['time'] as String,
                                      style: TextStyle(
                                        fontSize: isTablet ? 5.sp:11.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFFFF7A00),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),

                    // Divider (dotted-like)
                    Row(
                      children: List.generate(
                        40,
                            (index) => Expanded(
                          child: Container(
                            height: 1,
                            color: index.isEven
                                ? Colors.grey[300]
                                : Colors.transparent,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 5.h),

                    // Food items
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2FAFF),
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                          child: Text(
                            order['items'] as String,
                            style: TextStyle(
                              fontSize: isTablet ? 5.sp:10.sp,
                              color: Colors.black87,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),

                        SizedBox(width: 2.w),

                        // Status Row
                        Row(
                          children: [
                            Text(
                              order['status'] as String,
                              style: TextStyle(
                                fontSize:isTablet ? 6.sp: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF2EB590),
                              ),
                            ),
                            SizedBox(width: 5.w),
                            Container(
                              height:isTablet ? 3.h: 6.h,
                              width:isTablet ? 3.h: 6.h,
                              decoration: BoxDecoration(
                                color: const Color(0xFF2EB590),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
