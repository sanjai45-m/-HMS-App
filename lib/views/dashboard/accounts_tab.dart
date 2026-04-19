import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../widgets/dashboard/account/account_summary_card.dart';
import '../../widgets/dashboard/account/recent_transactions_card.dart';


class AccountsTab extends StatelessWidget {
  final bool isTablet;

  const AccountsTab({super.key, required this.isTablet});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Padding(
            padding: EdgeInsets.only(top: 5.h),
            child: AccountSummaryCard(),
          ),

          SizedBox(height: 12.h),

          RecentTransactionsSection(),

          SizedBox(height: 12.h),
        ],
      ),
    );
  }
}