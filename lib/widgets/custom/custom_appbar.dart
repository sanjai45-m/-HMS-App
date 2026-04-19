import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../core/utils/helpers.dart';
import '../../models/branch/getall_branch_details_model.dart';
import '../../providers/branch/getall_branch_provider.dart';
import '../../providers/branch/selected_branch_provider.dart';
import '../../views/menu/menu_screen.dart';

class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  final bool isTablet;
  final String title;
  final String? subtitle;
  final Widget? tabBar;
  final double? customHeight;
  final Widget? endWidget;

  const CustomAppBar({
    Key? key,
    required this.isTablet,
    required this.title,
    this.subtitle,
    this.tabBar,
    this.customHeight,
    this.endWidget,
  }) : super(key: key);

  double get _headerHeight => 80.h;
  double get _tabBarHeight => tabBar == null ? 0 : 44.h;

  @override
  Size get preferredSize =>
      Size.fromHeight((customHeight ?? _headerHeight) + _tabBarHeight);

  @override
  State<CustomAppBar> createState() => _CustomAppBarState();
}

class _CustomAppBarState extends State<CustomAppBar> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchAndSetInitialBranch();
    });
  }

  Future<void> _fetchAndSetInitialBranch() async {
    final branchProvider = Provider.of<GetAllBranchProvider>(
      context,
      listen: false,
    );
    final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
      context,
      listen: false,
    );

    if (branchProvider.branches.isEmpty) {
      await branchProvider.fetchAllBranches();
    }
    if (mounted &&
        branchProvider.branches.isNotEmpty &&
        !selectedBranchProvider.isInitialized) {
      selectedBranchProvider.setSelectedBranch(branchProvider.branches.last);
    }
  }

  @override
  Widget build(BuildContext context) {
    final branchProvider = context.watch<GetAllBranchProvider>();
    final selectedBranchProvider = context.watch<SelectedBranchProvider>();
    final branches = branchProvider.branches
        .where((b) => b.branchIsActive)
        .toList();


    BranchModel? dropdownValue = selectedBranchProvider.selectedBranch != null
        ? branches.firstWhere(
            (b) =>
                b.branchId == selectedBranchProvider.selectedBranch!.branchId,
            orElse: () =>
                branches.isEmpty ? null as BranchModel : branches.first,
          )
        : (branches.isNotEmpty ? branches.first : null);

    return AppBar(
      automaticallyImplyLeading: false,
      elevation: 0,
      backgroundColor: Colors.transparent,
      toolbarHeight: widget._headerHeight,
      flexibleSpace: SizedBox.expand(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF75985E), Color(0xFF567A3F)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          padding: EdgeInsets.only(
            left: 16.w,
            right: 16.w,
            top: widget.isTablet ? 28.h : 20.h,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () {
                  pushFast(context, MenuScreen(), ms: 100);
                },
                child: Image.asset(
                  'assets/images/menu.png',
                  width: widget.isTablet ? 22.sp : 35.sp,
                  height: widget.isTablet ? 22.sp : 35.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: 15.h),

                    Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: widget.isTablet ? 10.sp : 14.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),

                    SizedBox(height: 1.h),
                    if (widget.subtitle != null) ...[
                      Text(
                        widget.subtitle!,
                        style: TextStyle(
                          fontSize: widget.isTablet ? 8.sp : 10.sp,
                          color: Colors.white70,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      SizedBox(height: 4.h),
                    ],

                    Align(
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: widget.isTablet ? 130.w : 160.w,
                        ),
                        child: DropdownButton2<BranchModel>(
                          isDense: true,
                          value: dropdownValue,
                          underline: const SizedBox.shrink(),
                          hint: branchProvider.isLoading
                              ? Text(
                                  'Loading branches...',
                                  style: TextStyle(
                                    fontSize: widget.isTablet ? 8.sp : 10.sp,
                                    color: const Color(0xFFFFC672),
                                    fontWeight: FontWeight.w400,
                                  ),
                                )
                              : null,
                          onChanged: (BranchModel? newValue) {
                            if (newValue != null) {
                              Provider.of<SelectedBranchProvider>(
                                context,
                                listen: false,
                              ).setSelectedBranch(newValue);
                            }
                          },
                          buttonStyleData: ButtonStyleData(
                            height: widget.isTablet ? 16.h : 18.h,
                            padding: EdgeInsets.symmetric(horizontal: 1.w),
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            overlayColor: WidgetStateProperty.all(
                              Colors.transparent,
                            ),
                          ),
                          iconStyleData: IconStyleData(
                            icon: const Icon(
                              Icons.keyboard_arrow_down_outlined,
                              color: Colors.white,
                            ),
                            iconSize: widget.isTablet ? 14.sp : 16.sp,
                          ),
                          selectedItemBuilder: (context) => branches
                              .map(
                                (b) => Text(
                                  b.branchName,
                                  style: TextStyle(
                                    fontSize: widget.isTablet ? 8.sp : 9.sp,
                                    color: const Color(0xFFFFC672),
                                    fontWeight: FontWeight.w400,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              )
                              .toList(),
                          dropdownStyleData: DropdownStyleData(
                            maxHeight: 150.h,
                            width: widget.isTablet ? 160.w : 80.w,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8.r),
                              color: Colors.white,
                            ),
                            elevation: 2,
                            offset: Offset(0, -2.h),
                          ),
                          items: branches
                              .map(
                                (b) => DropdownMenuItem<BranchModel>(
                                  value: b,
                                  child: Text(
                                    b.branchName,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: widget.isTablet ? 8.sp : 11.sp,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (widget.endWidget != null) ...[
                SizedBox(width: 8.w),
                widget.endWidget!,
              ]

              // Image.asset(
              //   'assets/images/notification.png',
              //   width: widget.isTablet ? 22.sp : 35.sp,
              //   height: widget.isTablet ? 22.sp : 35.sp,
              // ),
            ],
          ),
        ),
      ),

      bottom: widget.tabBar == null
          ? null
          : PreferredSize(
              preferredSize: Size.fromHeight(widget._tabBarHeight),
              child: Container(
                color: Colors.white,
                margin: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                child: widget.tabBar,
              ),
            ),

    );
  }
}
