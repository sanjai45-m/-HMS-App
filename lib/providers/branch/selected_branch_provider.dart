import 'package:flutter/material.dart';
import '../../models/branch/getall_branch_details_model.dart';

class SelectedBranchProvider with ChangeNotifier {
  BranchModel? _selectedBranch;
  String? _selectedBranchId;
  bool _isInitialized = false;

  BranchModel? get selectedBranch => _selectedBranch;
  String? get selectedBranchId => _selectedBranchId;
  String? get selectedBranchName => _selectedBranch?.branchName;
  bool get isInitialized => _isInitialized;

  void setSelectedBranch(BranchModel branch) {
    _selectedBranch = branch;
    _selectedBranchId = branch.branchId.toString();
    _isInitialized = true;
    notifyListeners();
  }

  void clearSelectedBranch() {
    _selectedBranch = null;
    _selectedBranchId = null;
    _isInitialized = false;
    notifyListeners();
  }

  bool get hasSelectedBranch => _selectedBranch != null;
}
