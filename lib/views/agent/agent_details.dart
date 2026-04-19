import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/helpers.dart';
import 'package:hms_backoffice/views/agent/agent_main_screen.dart';
import 'package:hms_backoffice/views/agent/update_agent_screen.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:provider/provider.dart';

import '../../models/travel_agent/travel_agent_response_model.dart';
import '../../providers/travel_agent/travel_agent_provider.dart';

class AgentDetailScreen extends StatelessWidget {
  final int? agentId;
  final TravelAgentItem? agentData;
  final bool canEditAndDelete;

  const AgentDetailScreen({super.key, this.agentId, this.agentData,required this.canEditAndDelete,});

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;

    final TravelAgentItem? agent =
        agentData ??
        (agentId != null ? _getAgentFromProvider(context, agentId!) : null);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => AgentMainScreen()),
          );
        }
      },

      child: Scaffold(
        backgroundColor: const Color(0xfff3f4f6),
        appBar: GradientAppBar(title: "Agent Details"),
        body: agent != null
            ? _buildAgentDetailContent(agent, context, isTablet)
            : _buildLoadingOrError(context),
      ),
    );
  }

  TravelAgentItem? _getAgentFromProvider(BuildContext context, int id) {
    final provider = Provider.of<TravelAgentProvider>(context, listen: false);

    final allAgents = provider.getAllAgents();
    return allAgents.firstWhere((agent) => agent.id == id);
  }

  Widget _buildLoadingOrError(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16.h),
          Text(
            "Loading agent details...",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 14.sp,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgentDetailContent(
    TravelAgentItem agent,
    BuildContext context,
    bool isTablet,
  ) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.h),
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 5.r,
                  ),
                  decoration: BoxDecoration(color: Colors.white),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Text(
                            "Agent Details",
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: isTablet ? 8.sp : 14.sp,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      if(canEditAndDelete)
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              pushFast(
                                context,
                                UpdateAgentScreen(agentData: agent,canEditAndDelete: canEditAndDelete,),
                                ms: 100,
                              );
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECF0FF),
                                borderRadius: BorderRadius.circular(5.r),
                              ),
                              child: Row(
                                children: [
                                  Image.asset('assets/images/edit_purple.png', width:isTablet ? 10.w :15.w,
                                      height: isTablet ? 10.h : 18.h),
                                  SizedBox(width: 4.w),
                                  Text(
                                    "Edit",
                                    style: TextStyle(fontSize: isTablet ? 7.sp : 10.sp,fontWeight: FontWeight.w600, color: const Color(0xFF475CB2)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.h),

                _buildAgentCard(agent, isTablet),
                SizedBox(height: 10.h),
                _buildActivitySummary(agent, isTablet),
                SizedBox(height: 10.h),
                _buildContactAddress(agent, isTablet),
                SizedBox(height: 10.h),
                _buildCommissionDetails(agent, isTablet),
                SizedBox(height: 50.h),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAgentCard(TravelAgentItem agent, bool isTablet) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 10.w),
      padding: EdgeInsets.all(16.r),
      decoration: _boxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: isTablet ? 18.r : 28.r,
                backgroundColor: Colors.blue.shade100,
                child: Icon(
                  Icons.apartment,
                  color: Colors.blue,
                  size: isTablet ? 10.sp : 28.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      agent.agentName.isNotEmpty
                          ? agent.agentName
                          : "Corporate Towers Inc.",
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: isTablet ? 8.sp : 12.sp,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      agent.agentType.isNotEmpty
                          ? agent.agentType
                          : "Travel Agency",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: agent.status
                      ? Colors.green.shade50
                      : Colors.red.shade50,
                  border: Border.all(
                    color: agent.status
                        ? const Color(0xFFD7F2CD)
                        : Colors.transparent,
                  ),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  agent.status ? "Active" : "Inactive",
                  style: TextStyle(
                    color: agent.status ? Colors.green : Colors.red,
                    fontSize: isTablet ? 8.sp : 12.sp,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.person_outline,
                    size: isTablet ? 10.sp : 18.sp,
                    color: Colors.grey,
                  ),
                  SizedBox(width: 8.w),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Contact Person",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          color: Colors.grey,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        agent.contactPersonName.isNotEmpty
                            ? agent.contactPersonName
                            : "No Name",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  Icon(
                    Icons.call,
                    size: isTablet ? 10.sp : 18.sp,
                    color: Colors.grey,
                  ),
                  SizedBox(width: 8.w),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Mobile",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          color: Colors.grey,
                        ),
                      ),
                      SizedBox(height: 4.h),

                      Text(
                        agent.contactNumber.isNotEmpty
                            ? "+91 ${agent.contactNumber}"
                            : "+91 12345 67890",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActivitySummary(TravelAgentItem agent, bool isTablet) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 10.w),
      padding: EdgeInsets.all(16.r),
      decoration: _boxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Agent Activity Summary",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 16.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _summaryBox(
                "Total Bookings",
                agent.totalBookings.toString(),
                isTablet,
              ),
              _summaryBox(
                "Commission Earned",
                agent.commissionEarned.toString(),
                isTablet,
              ),
            ],
          ),
          SizedBox(height: 12.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _summaryBox(
                "Pending Settlement",
                agent.pendingPayment.toString(),
                isTablet,
              ),
              _summaryBox("Last Booking", agent.lastBooking, isTablet),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryBox(String label, String value, bool isTablet) {
    return Container(
      width: 142.w,
      height: isTablet ? 60.h : 80.h,
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.blue,
              fontSize: isTablet ? 7.sp : 11.sp,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: isTablet ? 8.sp : 12.sp,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // CONTACT & ADDRESS
  // ---------------------------------------------------------------------------
  Widget _buildContactAddress(TravelAgentItem agent, bool isTablet) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 10.w),

      padding: EdgeInsets.all(16.r),
      decoration: _boxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Contact & Address Information",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 16.h),

          _infoRow(
            "Mobile",
            agent.contactNumber.isNotEmpty ? "+91 ${agent.contactNumber}" : "",
            "Alternate",
            agent.alternateNumber != null && agent.alternateNumber!.isNotEmpty
                ? "+91 ${agent.alternateNumber}"
                : "",
            isTablet,
          ),
          SizedBox(height: 16.h),

          _singleInfo(
            "Address",
            agent.address.isNotEmpty ? agent.address : "",
            isTablet,
          ),
        ],
      ),
    );
  }

  Widget _infoRow(
    String leftLabel,
    String leftValue,
    String rightLabel,
    String rightValue,
    bool isTablet,
  ) {
    return Row(
      children: [
        Expanded(child: _singleInfo(leftLabel, leftValue, isTablet)),
        SizedBox(width: 20.w),
        Expanded(child: _singleInfo(rightLabel, rightValue, isTablet)),
      ],
    );
  }

  Widget _singleInfo(String label, String value, bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey,
            fontSize: isTablet ? 7.sp : 12.sp,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildCommissionDetails(TravelAgentItem agent, bool isTablet) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 10.w),

      padding: EdgeInsets.all(16.r),
      decoration: _boxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Commission & Settlement Details",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 16.h),

          _infoRow(
            "Commission Type",
            agent.commissionType.isNotEmpty
                ? agent.commissionType
                : "Percentage",
            "Value",
            "${agent.commissionValue}${agent.commissionType == 'Fixed Amount' ? '' : '%'}",
            isTablet,
          ),
          SizedBox(height: 16.h),

          _infoRow(
            "Billing Cycle",
            agent.billingCycle.isNotEmpty ? agent.billingCycle : "Monthly",
            "Applied On",
            agent.commissionAppliedOn.isNotEmpty
                ? agent.commissionAppliedOn
                : "Room Tariff",
            isTablet,
          ),
          SizedBox(height: 16.h),

          _infoRow(
            "Settlement Type",
            agent.settlementType.isNotEmpty
                ? agent.settlementType
                : "Bank Transfer",
            "Credit Limit",
            "₹${agent.creditLimit.toStringAsFixed(0)}",
            isTablet,
          ),
          SizedBox(height: 16.h),

          _infoRow(
            "Payment Terms",
            agent.paymentTerms.isNotEmpty ? agent.paymentTerms : "Net 30",
            "Status",
            agent.status ? "Active" : "Inactive",
            isTablet,
          ),
        ],
      ),
    );
  }

  BoxDecoration _boxDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8.r),
    );
  }
}
