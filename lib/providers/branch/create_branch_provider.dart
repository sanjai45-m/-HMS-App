import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/branch/create_branch_model.dart';
import '../login/refresh_token_provider.dart';

class CreateBranchProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> createBranch(
    CreateBranchModel branch,
    List<File>? hotelImages,
  ) async {
    try {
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

      Uri url = Uri.parse("${BaseUrl.apiUrl}Branch/CreateBranch");

      var request = http.MultipartRequest('POST', url);
      request.headers['Authorization'] = 'Bearer $accessToken';

      final fields = <String, String>{
        "BranchName": branch.branchName,
        "Description": branch.description ?? '',
        "StarRating": branch.starRating.toString(),
        "CountryCode": branch.countryCode,
        "TelephoneNumber": branch.telephoneNumber,
        "Email": branch.email,
        "Gstnumer": branch.gstNumber,
        "OrganizationId": branch.organizationId.toString(),
        "BankDetailsJson": (branch.bankDetailsJson != null && branch.bankDetailsJson!.isNotEmpty)
            ? jsonEncode(branch.bankDetailsJson)
            : jsonEncode([]),
      };

      if (branch.address != null) {
        final addr = branch.address!;
        if (addr.country.trim().isNotEmpty) {
          fields["Address.Country"] = addr.country.trim();
        }
        if (addr.state.trim().isNotEmpty) {
          fields["Address.State"] = addr.state.trim();
        }
        if (addr.city.trim().isNotEmpty) {
          fields["Address.City"] = addr.city.trim();
        }
        if (addr.addressLine1.trim().isNotEmpty) {
          fields["Address.AddressLine1"] = addr.addressLine1.trim();
        }
        if ((addr.addressLine2 ?? '').trim().isNotEmpty) {
          fields["Address.AddressLine2"] = addr.addressLine2!.trim();
        }
        if ((addr.addressLine3 ?? '').trim().isNotEmpty) {
          fields["Address.AddressLine3"] = addr.addressLine3!.trim();
        }
        if ((addr.latitude ?? '').trim().isNotEmpty) {
          fields["Address.Latitude"] = addr.latitude!.trim();
        }
        if ((addr.longitude ?? '').trim().isNotEmpty) {
          fields["Address.Longitude"] = addr.longitude!.trim();
        }
        fields["Address.IsActive"] = addr.isActive.toString();
      }


      request.fields.addAll(fields);
      debugPrint('CreateBranch request.fields: $fields');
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
