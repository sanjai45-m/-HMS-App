import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../core/utils/device_utils.dart';
import '../../providers/food/food_type_provider.dart';

class FilterDialog extends StatefulWidget {
  final Size mediaQuery;
  final String? selectedSortOption;
  final String? selectedVegFilter;
  final List<int>
  selectedFoodTypeIds; // ✅ CHANGE: Now tracking IDs instead of names
  final Function(String?) onSortOptionChanged;
  final Function(String?) onVegFilterChanged;
  final Function(List<int>) onFoodTypeFilterChanged; // ✅ CHANGE: Now passes IDs
  final VoidCallback onClearFilters;
  final VoidCallback onApplyFilters;

  const FilterDialog({
    super.key,
    required this.mediaQuery,
    required this.selectedSortOption,
    required this.selectedVegFilter,
    required this.selectedFoodTypeIds,
    required this.onSortOptionChanged,
    required this.onVegFilterChanged,
    required this.onFoodTypeFilterChanged,
    required this.onClearFilters,
    required this.onApplyFilters,
  });

  @override
  State<FilterDialog> createState() => _FilterDialogState();
}

class _FilterDialogState extends State<FilterDialog> {
  late String? _selectedSortOption;
  late String? _selectedVegFilter;
  late List<int> _selectedFoodTypeIds; // ✅ CHANGE: Now tracking IDs

  @override
  void initState() {
    super.initState();
    // Initialize with the current values
    _selectedSortOption = widget.selectedSortOption;
    _selectedVegFilter = widget.selectedVegFilter;
    _selectedFoodTypeIds = List.from(widget.selectedFoodTypeIds);

    // Load food types when dialog opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final foodTypeProvider = Provider.of<FoodTypeProvider>(
        context,
        listen: false,
      );
      if (foodTypeProvider.foodTypes.isEmpty) {
        foodTypeProvider.fetchAllFoodTypes();
      }
    });
  }

  void _handleSortOptionChanged(String? option) {
    setState(() {
      _selectedSortOption = option;
    });
    widget.onSortOptionChanged(option);
  }

  void _handleVegFilterChanged(String? filter) {
    setState(() {
      _selectedVegFilter = filter;
    });
    widget.onVegFilterChanged(filter);
  }

  void _handleFoodTypeFilterChanged(int foodTypeId) {
    setState(() {
      if (_selectedFoodTypeIds.contains(foodTypeId)) {
        _selectedFoodTypeIds.remove(foodTypeId);
      } else {
        _selectedFoodTypeIds.add(foodTypeId);
      }
    });
    widget.onFoodTypeFilterChanged(_selectedFoodTypeIds);
  }

  void _handleClearFilters() {
    setState(() {
      _selectedSortOption = null;
      _selectedVegFilter = null;
      _selectedFoodTypeIds.clear();
    });
    widget.onClearFilters();
  }

  void _handleApplyFilters() {
    widget.onApplyFilters();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pop();
      },
      child: Container(
        color: Colors.transparent,
        child: Stack(
          children: [
            Positioned(
              bottom: 0,
              child: Container(
                width: widget.mediaQuery.width,
                height: widget.mediaQuery.height * 0.65,
                decoration: const BoxDecoration(
                  color: Color(0xFFF6F6F6),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(25.0),
                  ),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: widget.mediaQuery.width * 0.05,
                          vertical: DeviceUtils.isTablet(context)
                              ? widget.mediaQuery.height * 0.01
                              : widget.mediaQuery.height * 0.02,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Text(
                                'Filter & Sorting',
                                style: TextStyle(
                                  fontSize: DeviceUtils.isTablet(context)
                                      ? 8.sp
                                      : widget.mediaQuery.width * 0.04,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: DeviceUtils.isTablet(context)
                                  ? widget.mediaQuery.height * 0.01
                                  : widget.mediaQuery.height * 0.02,
                            ),

                            // Sort by Section
                            SectionWidget(
                              mediaQuery: widget.mediaQuery,
                              title: "Sort by",
                              hasFilters: true,
                              children: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  FilterButton(
                                    mediaQuery: widget.mediaQuery,
                                    label: 'Price - low to high',
                                    isSelected:
                                        _selectedSortOption ==
                                        'Price - low to high',
                                    onTap: () {
                                      _handleSortOptionChanged(
                                        'Price - low to high',
                                      );
                                    },
                                  ),
                                  FilterButton(
                                    mediaQuery: widget.mediaQuery,
                                    label: 'Price - high to low',
                                    isSelected:
                                        _selectedSortOption ==
                                        'Price - high to low',
                                    onTap: () {
                                      _handleSortOptionChanged(
                                        'Price - high to low',
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(
                              height: DeviceUtils.isTablet(context)
                                  ? widget.mediaQuery.height * 0.01
                                  : widget.mediaQuery.height * 0.02,
                            ),

                            // Veg & Non Veg Preference Section
                            SectionWidget(
                              mediaQuery: widget.mediaQuery,
                              title: "Veg & Non Veg Preference",
                              hasFilters: true,
                              children: Row(
                                children: [
                                  FilterIconButtons(
                                    mediaQuery: widget.mediaQuery,
                                    label: "Veg",
                                    isSelected: _selectedVegFilter == "Veg",
                                    imagePath: 'assets/images/green.png',
                                    onTap: () {
                                      _handleVegFilterChanged("Veg");
                                    },
                                  ),
                                  const SizedBox(width: 10),
                                  FilterIconButtons(
                                    mediaQuery: widget.mediaQuery,
                                    label: "Non Veg",
                                    isSelected: _selectedVegFilter == "Non Veg",
                                    imagePath: 'assets/images/non_veg.png',
                                    onTap: () {
                                      _handleVegFilterChanged("Non Veg");
                                    },
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(
                              height: DeviceUtils.isTablet(context)
                                  ? widget.mediaQuery.height * 0.01
                                  : widget.mediaQuery.height * 0.02,
                            ),

                            // Food Types Section (Dynamic from API)
                            Consumer<FoodTypeProvider>(
                              builder: (context, foodTypeProvider, child) {
                                return _buildFoodTypesSection(foodTypeProvider);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Bottom Buttons
                    Container(
                      color: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 1,
                        vertical: DeviceUtils.isTablet(context) ? 6 : 12,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFF1F1F1),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    vertical: DeviceUtils.isTablet(context) ? 8 : 12,
                                  ).r,
                                  elevation: 0,
                                ),
                                onPressed: _handleClearFilters,
                                child: Text(
                                  'Cancel',
                                  style: TextStyle(
                                    fontSize: DeviceUtils.isTablet(context) ? 7.sp : 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF000000),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: widget.mediaQuery.width * 0.04),
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF75985E),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    vertical: DeviceUtils.isTablet(context) ? 8 : 12,
                                  ).r,
                                  elevation: 0,
                                ),
                                onPressed: _handleApplyFilters,
                                child: Text(
                                  'Apply Filter',
                                  style: TextStyle(
                                    fontSize: DeviceUtils.isTablet(context) ? 7.sp : 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Close Button
            Positioned(
              top: widget.mediaQuery.height * 0.25,
              left: (widget.mediaQuery.width / 2) - 25,
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: const BoxDecoration(
                    color: Colors.black,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFoodTypesSection(FoodTypeProvider foodTypeProvider) {
    if (foodTypeProvider.isLoading) {
      return SectionWidget(
        mediaQuery: widget.mediaQuery,
        title: "Food Types",
        hasFilters: true,
        children: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 20.h),
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    if (foodTypeProvider.errorMessage != null) {
      return SectionWidget(
        mediaQuery: widget.mediaQuery,
        title: "Food Types",
        hasFilters: true,
        children: Column(
          children: [
            Text(
              'Failed to load food types',
              style: TextStyle(
                color: Colors.red,
                fontSize: DeviceUtils.isTablet(context) ? 7.sp : 12.sp,
              ),
            ),
            SizedBox(height: 8.h),
            ElevatedButton(
              onPressed: () => foodTypeProvider.fetchAllFoodTypes(),
              child: Text(
                'Retry',
                style: TextStyle(
                  fontSize: DeviceUtils.isTablet(context) ? 7.sp : 10.sp,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (foodTypeProvider.foodTypes.isEmpty) {
      return SectionWidget(
        mediaQuery: widget.mediaQuery,
        title: "Food Types",
        hasFilters: false,
        children: SizedBox.shrink(),
      );
    }

    return SectionWidget(
      mediaQuery: widget.mediaQuery,
      title: "Food Types",
      hasFilters: true,
      children: Wrap(
        spacing: widget.mediaQuery.width * 0.02,
        runSpacing: widget.mediaQuery.height * 0.01,
        children: foodTypeProvider.foodTypes.map((foodType) {
          return OthersButton(
            mediaQuery: widget.mediaQuery,
            label: foodType.foodTypeName,
            isSelected: _selectedFoodTypeIds.contains(
              foodType.foodTypeId,
            ), // ✅ CHANGE: Check by ID
            onTap: () {
              _handleFoodTypeFilterChanged(
                foodType.foodTypeId,
              ); // ✅ CHANGE: Pass ID
            },
          );
        }).toList(),
      ),
    );
  }
}

class FilterButton extends StatelessWidget {
  final Size mediaQuery;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const FilterButton({
    super.key,
    required this.mediaQuery,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16.0),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFFFADDCD)
                : const Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFFE74C3C)
                  : const Color(0xFFEFEFEF),
              width: 1,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? const Color(0xFFF36D27)
                  : const Color(0xFF000000),
              fontWeight: FontWeight.w500,
              fontSize: DeviceUtils.isTablet(context)
                  ? 7.sp
                  : mediaQuery.width * 0.034,
            ),
          ),
        ),
      ),
    );
  }
}

class SectionWidget extends StatelessWidget {
  final Size mediaQuery;
  final String title;
  final Widget children;
  final bool hasFilters;

  const SectionWidget({
    super.key,
    required this.mediaQuery,
    required this.title,
    required this.children,
    required this.hasFilters,
  });

  @override
  Widget build(BuildContext context) {
    final isOthersSection = title == "Others";

    if (isOthersSection && !hasFilters) {
      return const SizedBox.shrink();
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 0.99,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Orange Bar Row (no padding)
          Row(
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFF36D27),
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(10),
                    bottomRight: Radius.circular(10),
                  ),
                ),
                margin: EdgeInsets.only(
                  top: DeviceUtils.isTablet(context)
                      ? mediaQuery.height * 0.002
                      : mediaQuery.height * 0.008,
                ),
                height: DeviceUtils.isTablet(context)
                    ? mediaQuery.height * 0.022
                    : mediaQuery.height * 0.028,
                width: DeviceUtils.isTablet(context)
                    ? mediaQuery.width * 0.010
                    : mediaQuery.width * 0.010,
              ),

              Padding(
                padding: const EdgeInsets.only(top: 12, left: 10),
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: DeviceUtils.isTablet(context) ? 8.sp : 12.sp,
                  ),
                ),
              ),
            ],
          ),

          // Padded content
          Padding(
            padding: EdgeInsets.only(
              bottom: DeviceUtils.isTablet(context) ? 6.0 : 10.0,
              top: DeviceUtils.isTablet(context) ? 2 : 4,
              left: 15,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: DeviceUtils.isTablet(context)
                      ? mediaQuery.height * 0.005
                      : mediaQuery.height * 0.01,
                ),
                children,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OthersButton extends StatelessWidget {
  final Size mediaQuery;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const OthersButton({
    super.key,
    required this.mediaQuery,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFADDCD) : const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFE74C3C)
                : const Color(0xFFEFEFEF),
            width: 1,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? const Color(0xFFF36D27)
                : const Color(0xFF000000),
            fontWeight: FontWeight.w500,
            fontSize: DeviceUtils.isTablet(context) ? 7.sp : 12.sp,
          ),
        ),
      ),
    );
  }
}

class FilterIconButtons extends StatelessWidget {
  final Size mediaQuery;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final String imagePath;

  const FilterIconButtons({
    super.key,
    required this.mediaQuery,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFADDCD) : const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFE74C3C)
                : const Color(0xFFEFEFEF),
            width: 1,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(imagePath, width: mediaQuery.width * 0.035, height: 16),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? const Color(0xFFF36D27)
                    : const Color(0xFF000000),
                fontWeight: FontWeight.w500,
                fontSize: DeviceUtils.isTablet(context)
                    ? 7.sp
                    : mediaQuery.width * 0.034,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
