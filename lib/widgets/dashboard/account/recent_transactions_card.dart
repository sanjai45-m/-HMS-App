import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_builder/responsive_builder.dart';

class RecentTransactionsSection extends StatelessWidget {
  const RecentTransactionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> transactions = [
      {
        'room': 'Room 405',
        'title': 'Check-in',
        'time': '09:30 AM',
        'amount': 3500.0,
        'method': 'Card',
        'methodColor': const Color(0xFFEAF7F0),
        'methodIcon': 'assets/images/card.png',
      },
      {
        'room': 'Room 306',
        'title': 'Check-in',
        'time': '10:00 AM',
        'amount': 4200.0,
        'method': 'Cash',
        'methodColor': const Color(0xFFEFF6FF),
        'methodIcon': 'assets/images/card.png',
      },
      {
        'room': 'Suite 201',
        'title': 'Check-in',
        'time': '11:00 AM',
        'amount': 7800.0,
        'method': 'Card',
        'methodColor': const Color(0xFFEAF7F0),
        'methodIcon': 'assets/images/card.png',
      },
      {
        'room': 'Room 102',
        'title': 'Check-in',
        'time': '12:00 PM',
        'amount': 2800.0,
        'method': 'UPI',
        'methodColor': const Color(0xFFF0F7FF),
        'methodIcon': 'assets/images/card.png',
      },
      {
        'room': 'Room 102',
        'title': 'Check-in',
        'time': '12:00 PM',
        'amount': 2800.0,
        'method': 'UPI',
        'methodColor': const Color(0xFFF0F7FF),
        'methodIcon': 'assets/images/card.png',
      },
    ];

    return  ResponsiveBuilder(builder: (context, sizingInfo) {
      final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
     return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Container(
          color: Colors.white,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Transactions',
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

        SizedBox(height: 8.h),

        // List container background
        Container(
          color: const Color(0xFFF9F9F9),
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: transactions.length,
            separatorBuilder: (_, __) => SizedBox(height: 8.h),
            itemBuilder: (context, index) {
              final tx = transactions[index];

              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0x14000000),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title and time
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${tx['room']} - ${tx['title']}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp:13.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Amount
                        Text(
                          '₹${(tx['amount'] as num).toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: isTablet ? 10.sp:14.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1FAF62),
                          ),
                        ),
                      ],
                    ),

                    // Payment chip aligned right
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          tx['time'] as String,
                          style: TextStyle(
                            fontSize:isTablet ? 8.sp: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF827D7A),
                          ),
                        ),

                        Container(
                          padding:
                          EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F6FF),
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                          child: Row(
                            children: [
                              Image.asset(
                                tx['methodIcon'],
                                width: isTablet ? 10.w:14.w,
                                height:isTablet ? 10.h: 14.h,
                              ),
                              SizedBox(width: 6.w),
                              Text(
                                tx['method'] as String,
                                style: TextStyle(
                                  fontSize:isTablet ? 8.sp: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF2F2C2A),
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
            },
          ),
        ),
      ],
    );
  });
}
}
