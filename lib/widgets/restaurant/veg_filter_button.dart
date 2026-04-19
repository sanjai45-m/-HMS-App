// widgets/restaurant/veg_filter_button.dart
import 'package:flutter/material.dart';

import 'filter_dialog.dart';

class DeviceUtils {
  static bool isTablet(BuildContext context) {
    final shortestSide = MediaQuery.of(context).size.shortestSide;
    return shortestSide > 600;
  }
}

class VegFilterButtons extends StatefulWidget {
  final String? selectedVegFilter;
  final String? selectedSortOption;
  final List<int> selectedFoodTypeIds; // ✅ ADD: Track food type IDs
  final Function(String?) onVegFilterChanged;
  final Function(String?) onSortOptionChanged;
  final Function(List<int>)
  onFoodTypeFilterChanged; // ✅ ADD: Callback for food type IDs

  const VegFilterButtons({
    super.key,
    required this.selectedVegFilter,
    required this.selectedFoodTypeIds,
    required this.onVegFilterChanged,
    required this.onFoodTypeFilterChanged,
    required this.onSortOptionChanged,
    required this.selectedSortOption,
  });

  @override
  State<VegFilterButtons> createState() => _VegFilterButtonsState();
}

class _VegFilterButtonsState extends State<VegFilterButtons> {
  String? _selectedSortOption;
  String? _selectedVegFilter;
  List<int> _selectedFoodTypeIds = []; // ✅ CHANGE: Now tracking IDs

  @override
  void initState() {
    super.initState();
    _selectedSortOption = widget.selectedSortOption;
    _selectedVegFilter = widget.selectedVegFilter;
    _selectedFoodTypeIds = List.from(widget.selectedFoodTypeIds);
  }

  @override
  void didUpdateWidget(covariant VegFilterButtons oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update local state when parent state changes
    if (widget.selectedSortOption != oldWidget.selectedSortOption) {
      _selectedSortOption = widget.selectedSortOption;
    }
    if (widget.selectedVegFilter != oldWidget.selectedVegFilter) {
      _selectedVegFilter = widget.selectedVegFilter;
    }
    if (widget.selectedFoodTypeIds != oldWidget.selectedFoodTypeIds) {
      _selectedFoodTypeIds = List.from(widget.selectedFoodTypeIds);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context).size;

    return Row(
      children: [
        Padding(
          padding: EdgeInsets.only(left: mediaQuery.width * 0.045),
          child: SizedBox(
            height: mediaQuery.height * 0.045,
            width: DeviceUtils.isTablet(context)
                ? mediaQuery.width * 0.15
                : mediaQuery.width * 0.24,
            child: OutlinedButton.icon(
              onPressed: () {
                _showFilterDialog(context);
              },
              icon: Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Image.asset(
                  'assets/images/sort.png',
                  height: DeviceUtils.isTablet(context)
                      ? mediaQuery.width * 0.02
                      : mediaQuery.width * 0.045,
                  width: DeviceUtils.isTablet(context)
                      ? mediaQuery.width * 0.02
                      : mediaQuery.width * 0.045,
                  fit: BoxFit.contain,
                ),
              ),
              label: Row(
                children: [
                  Text(
                    "Filters",
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: DeviceUtils.isTablet(context)
                          ? mediaQuery.width * 0.020
                          : mediaQuery.width * 0.031,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(width: mediaQuery.width * 0.01),
                  Image.asset(
                    'assets/images/ardown.png',
                    height: DeviceUtils.isTablet(context)
                        ? mediaQuery.width * 0.020
                        : mediaQuery.width * 0.035,
                    width: DeviceUtils.isTablet(context)
                        ? mediaQuery.width * 0.020
                        : mediaQuery.width * 0.035,
                    fit: BoxFit.contain,
                  ),
                ],
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFEFEFEF)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                foregroundColor: Colors.white,
                backgroundColor: Colors.white,
                padding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showFilterDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width,
      ),
      builder: (context) => FilterDialog(
        mediaQuery: MediaQuery.of(context).size,
        selectedSortOption: _selectedSortOption,
        selectedVegFilter: _selectedVegFilter,
        selectedFoodTypeIds: _selectedFoodTypeIds, // ✅ UPDATE: Pass IDs
        onSortOptionChanged: (option) {
          setState(() {
            _selectedSortOption = option;
          });
        },
        onVegFilterChanged: (filter) {
          setState(() {
            _selectedVegFilter = filter;
          });
        },
        onFoodTypeFilterChanged: (foodTypeIds) {
          // ✅ UPDATE: New callback
          setState(() {
            _selectedFoodTypeIds = List.from(foodTypeIds);
          });
        },
        onClearFilters: () {
          setState(() {
            _selectedSortOption = null;
            _selectedVegFilter = null;
            _selectedFoodTypeIds.clear();
          });
        },
        onApplyFilters: () {
          // Apply filters and notify parent
          widget.onVegFilterChanged(_selectedVegFilter);
          widget.onFoodTypeFilterChanged(
            _selectedFoodTypeIds,
          ); // ✅ UPDATE: Pass IDs
          widget.onSortOptionChanged(_selectedSortOption);

          print('Applied Filters:');
          print('Sort: $_selectedSortOption');
          print('Veg Filter: $_selectedVegFilter');
          print('Food Type IDs: $_selectedFoodTypeIds');
          Navigator.of(context).pop();
        },
      ),
    );
  }
}
