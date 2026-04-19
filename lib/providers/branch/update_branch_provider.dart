import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/branch/update_branch_model.dart';
import '../login/refresh_token_provider.dart';

class UpdateBranchProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> updateBranch(
    UpdateBranchModel branch,
    List<File>? hotelImages,
  ) async {
    try {
      print('The update Branch is ${branch.toJson()}');
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();
      if (!isTokenValid) {
        _errorMessage = "Invalid or expired token.";
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      Uri url = Uri.parse("${BaseUrl.apiUrl}Branch/UpdateBranch");

      var request = http.MultipartRequest('POST', url);
      request.headers['Authorization'] = 'Bearer $accessToken';

      request.fields.addAll({
        "BranchId": branch.branchId.toString(),
        "BranchName": branch.branchName,
        "Description": branch.description ?? '',
        "StarRating": branch.starRating.toString(),
        "CountryCode": branch.countryCode,
        "TelephoneNumber": branch.telephoneNumber,
        "Email": branch.email,
        "Gstnumber": branch.gstNumber,
        "IsActive": branch.isActive.toString(),
        "OrganizationId": branch.organizationId.toString(),
        "Address.AddressId": branch.address!.addressId.toString(),
        "Address.Country": branch.address!.country.toString(),
        "Address.State": branch.address!.state.toString(),
        "Address.City": branch.address!.city.toString(),
        "Address.AddressLine1": branch.address!.addressLine1,
        "Address.AddressLine2": branch.address!.addressLine2 ?? '',
        "Address.AddressLine3": branch.address!.addressLine3 ?? '',
        "Address.Latitude": branch.address!.latitude ?? '',
        "Address.Longitude": branch.address!.longitude ?? '',
        "Address.IsActive": branch.address!.isActive.toString(),
        "BankDetailsJson": jsonEncode(branch.bankDetailsJson),
      });

      if (branch.imageIdsToDelete != null &&
          branch.imageIdsToDelete!.isNotEmpty) {
        for (final id in branch.imageIdsToDelete!) {
          request.fields['ImageIdsToDelete'] = id.toString();
        }
      }

      if (hotelImages != null && hotelImages.isNotEmpty) {
        for (var imageFile in hotelImages) {
          final mimeType =
              lookupMimeType(imageFile.path) ?? 'application/octet-stream';
          final file = await http.MultipartFile.fromPath(
            'HotelImage',
            imageFile.path,
            contentType: MediaType.parse(mimeType),
          );
          request.files.add(file);
        }
      }

      final response = await request.send();
      final responseString = await response.stream.bytesToString();
      final body = json.decode(responseString);

      if (response.statusCode == 200) {
        _successMessage = body['message'] ?? "Branch created successfully.";
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to create branch.";
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void resetMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
