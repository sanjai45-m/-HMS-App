import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../models/branch/getall_branch_details_model.dart';
import '../../models/packages/package_model.dart';
import '../../providers/packages/package_provider.dart';

class Package {
  final String? days;
  final String? title;
  final String? description;
  final String? price;
  final String? image;
  final PackageModel? packageModel; // Add reference to the model

  Package({
    this.days,
    this.title,
    this.description,
    this.price,
    this.image,
    this.packageModel,
  });
}

class PackagesBottomSheet extends StatelessWidget {
  final PackageProvider packageProvider;
  final BranchModel? selectedBranch;

  const PackagesBottomSheet({
    super.key,
    required this.packageProvider,
    this.selectedBranch,
  });

  List<PackageModel> get _filteredPackages {
    if (selectedBranch != null) {
      return packageProvider.getPackagesByBranch(selectedBranch!.branchId);
    }
    return packageProvider.packages;
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        return Container(
          height: MediaQuery.of(context).size.height * 0.60,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.card_travel, color: Colors.teal),
                        SizedBox(width: 8.w),
                        Text(
                          "Packages",
                          style: TextStyle(
                            fontSize: isTablet ? 10.sp : 13.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Loading State
              if (packageProvider.isLoading) ...[
                Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: CircularProgressIndicator(),
                  ),
                ),
              ]
              // Error State
              else if (packageProvider.errorMessage != null) ...[
                Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Failed to load packages',
                          style: TextStyle(
                            fontSize: isTablet ? 10.sp : 16.sp,
                            color: Colors.red,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          packageProvider.errorMessage!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            color: Colors.grey,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        ElevatedButton(
                          onPressed: () {
                            packageProvider.fetchAllPackages(
                              branchId: selectedBranch?.branchId,
                            );
                          },
                          child: Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
              ]
              // Empty State
              else if (_filteredPackages.isEmpty) ...[
                Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Text(
                      'No packages available',
                      style: TextStyle(
                        fontSize: isTablet ? 10.sp : 16.sp,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
              ]
              // Package List
              else ...[
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    itemCount: _filteredPackages.length,
                    itemBuilder: (context, index) {
                      final packageModel = _filteredPackages[index];
                      final pkg = packageModel.toUIPackage();

                      return GestureDetector(
                        onTap: () {
                          Navigator.pop(context, pkg);
                        },
                        child: Container(
                          margin: EdgeInsets.only(bottom: 6.h),
                          padding: EdgeInsets.all(8.w),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8.r),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x0D000000), // #0000000D
                                blurRadius: 32,
                                offset: Offset(0, 0),
                                spreadRadius: 0,
                              ),
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Image
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8.r),
                                child: Image.network(
                                  pkg.image ?? '',
                                  width: isTablet ? 40.w : 40.w,
                                  height: isTablet ? 40.w : 40.w,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    width: isTablet ? 40.w : 40.w,
                                    height: isTablet ? 40.w : 40.w,
                                    color: Colors.grey[200],
                                    child: Icon(
                                      Icons.image,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 12.w),

                              // Details
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      pkg.days ?? '',
                                      style: TextStyle(
                                        color: Colors.purple,
                                        fontSize: isTablet ? 8.sp : 10.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 2.h),
                                    Text(
                                      pkg.title ?? 'No Title',
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 2.h),
                                    Text(
                                      pkg.description ?? '',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 10.sp,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Price
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    pkg.packageModel!.packagePricePerPerson
                                        .toString(),
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF14BA6D),
                                    ),
                                  ),
                                  Text(
                                    "Per Person",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 11.sp,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
