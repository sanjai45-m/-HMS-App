import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../core/utils/constant.dart';
import '../../models/user/getalluser_model.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class GetAllUsersProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<UserModel> _users = [];
  List<UserModel> _availableRoles = [];
  int _page = 1;
  int _limit = 10;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  List<UserModel> get users => _users;

  List<UserModel> get availableRoles => _availableRoles;

  int get page => _page;

  int get limit => _limit;

  void setPage(int newPage) => _page = newPage;

  void setLimit(int newLimit) => _limit = newLimit;


  List<String> getUniqueRoles() {
    final roles = <String>{'All Roles'};

    if (_availableRoles.isNotEmpty) {
      for (var role in _availableRoles) {
        if (role.role.isNotEmpty) {
          roles.add(role.role.trim());
        }
      }
    }


    final roleList = roles.toList();
    roleList.sort();
    return roleList;
  }
  Future<bool> fetchAllUsers({
    String searchTerm = '',
    String? orderBy,
    String? order,
    int? roleId,
    bool? status,
    BuildContext? context,
  }) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      int? finalBranchId;
      if (context != null) {
        final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
          context,
          listen: false,
        );
        if (selectedBranchProvider.hasSelectedBranch) {
          finalBranchId = int.tryParse(
            selectedBranchProvider.selectedBranchId ?? '',
          );
        }
      }

      final url = Uri.parse("${BaseUrl.apiUrl}User/GetAllUsers");
      final request = GetAllUsersRequest(
        pagination: PageRequest(page: _page, limit: _limit),
        userrequest: UserRequest(
          roleId: roleId,
          branchId: finalBranchId,
          status: status,
          searchTerm: searchTerm,
          orderBy: orderBy ?? '',
          order: order ?? '',
          getAll: false,
        ),
      );

      final requestBody = json.encode(request.toJson());
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: requestBody,
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final responseModel = GetAllUsersResponse.fromJson(body);
        _users = responseModel.users;
        return true;
      } else {
        final body = json.decode(response.body);
        _errorMessage =
            body['message'] ??
            "Failed to fetch users. Status: ${response.statusCode}";
        return false;
      }
    } catch (e, stackTrace) {
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAvailableRoles(    BuildContext? context,
      ) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        return;
      }
      int? finalBranchId;
      if (context != null) {
        final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
          context,
          listen: false,
        );
        if (selectedBranchProvider.hasSelectedBranch) {
          finalBranchId = int.tryParse(
            selectedBranchProvider.selectedBranchId ?? '',
          );
        }
      }
      final request = GetAllUsersRequest(
        pagination: PageRequest(page: _page, limit: _limit),
        userrequest: UserRequest(
          roleId: null,
          branchId: finalBranchId,
          status: null,
          searchTerm: '',
          orderBy: '',
          order: '',
          getAll: false,
        ),
      );
final requestbody = json.encode(request.toJson());
      final accessToken = await tokenService.storage.read(key: 'access_token');
      final url = Uri.parse("${BaseUrl.apiUrl}User/GetAllUsers");
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: requestbody,
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        _availableRoles = GetAllUsersResponse.fromJson(body).users;
        print('=== AVAILABLE ROLES DEBUG === is ${_availableRoles}');
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching roles: $e');
    } finally {}
  }

  int? getRoleIdFromName(String roleName) {
    if (roleName == "All Roles") return null;
    // final role = _availableRoles.firstWhere(
    //       (role) => role.role.trim() == roleName.trim(),
    //   orElse: () => Role(id: -1, name: ''),
    // );
    //
    // if (role.roleId != -1) {
    //   return role.r;
    // }

    for (final user in _users) {
      if (user.role == roleName) {
        return user.roleId;
      }
    }

    // if (_availableRoles.isNotEmpty) {
    //   final role = _availableRoles.firstWhere(
    //     (role) => role.name == roleName,
    //     orElse: () => Role(id: -1, name: ''),
    //   );
    //   if (role.id != -1) {
    //     return role.id;
    //   }
    // }
    return null;
  }

  List<DropdownMenuItem<String>> getAdminUsersForDropdown() {
    return _users
        .where((user) => user.role.toLowerCase().contains('admin'))
        .map((user) {
          final displayText = formatUserName(user);
          return DropdownMenuItem<String>(
            value: user.userId.toString(),
            child: Text(displayText),
          );
        })
        .toList();
  }

  void clearData() {
    _users = [];
    _errorMessage = null;
    notifyListeners();
  }

  String formatUserName(UserModel user) {
    final employeeName = user.employeeName.isNotEmpty
        ? user.employeeName
        : user.userName;
    final role = user.role.isNotEmpty ? user.role : 'User';
    return '$employeeName ($role)';
  }

  List<DropdownMenuItem<String>> getUsersForDropdown() {
    return _users.map((user) {
      final displayText = formatUserName(user);
      return DropdownMenuItem<String>(
        value: user.userId.toString(),
        child: Text(displayText),
      );
    }).toList();
  }
}

class Role {
  final int id;
  final String name;

  Role({required this.id, required this.name});

  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      id: json['roleId'] ?? json['id'] ?? 0,
      name: json['roleName'] ?? json['name'] ?? '',
    );
  }
}
