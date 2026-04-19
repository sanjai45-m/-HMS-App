import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/daily_issue/create_daily_issue.dart';
import '../../models/daily_issue/update_daily_issue.dart' as update;
import '../../views/daily_issues_log/daily_issues_log_management.dart';
import '../login/refresh_token_provider.dart';

class CreateDailyIssueProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  bool _isSuccess = false;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  bool get isSuccess => _isSuccess;

  Future<bool> createDailyIssue({
    required DateTime dailyIssueTime,
    required int createdBy,
    required String roomNumber,
    required int branchId,
    required String staffName,
    required String dailyIssueStatus,
    required String issueType,
    String? description,
    List<File> documentFiles = const [],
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
      _isSuccess = false;
      notifyListeners();

      final List<DailyIssueDocument> documents = [];
      for (final file in documentFiles) {
        final bytes = await file.readAsBytes();
        final base64String = base64Encode(bytes);
        String extension = path.extension(file.path).toLowerCase();
        String mimeType;
        switch (extension) {
          case '.pdf': mimeType = 'application/pdf'; break;
          case '.jpg':
          case '.jpeg': mimeType = 'image/jpeg'; break;
          case '.png': mimeType = 'image/png'; break;
          case '.doc': mimeType = 'application/msword'; break;
          case '.docx': mimeType = 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'; break;
          default: mimeType = 'application/octet-stream';
        }

        final fullBase64 = 'data:$mimeType;base64,$base64String';
        documents.add(
          DailyIssueDocument(
            docId: 0,
            document: fullBase64,
          ),
        );
      }

      final dailyIssueData = CreateDailyIssue(
        dailyIssueTime: dailyIssueTime,
        createdBy: createdBy,
        roomNumber: roomNumber,
        branchId: branchId,
        staffName: staffName,
        dailyIssueStatus: dailyIssueStatus,
        description: description,
        dailyIssueDocuments: documents,
        issueType: issueType
      );

      log('Creating daily issue payload: ${dailyIssueData.toJson()}');

      final url = Uri.parse("${BaseUrl.apiUrl}DailyIssuesLog/CreateDailyIssuesLog");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: dailyIssueData.toRawJson(),
      );
      final rawJson = dailyIssueData.toRawJson();
      debugPrint("DAILY ISSUE RAW JSON => $rawJson");

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _isSuccess = true;
        _errorMessage = null;
        return true;
      } else {
        print(response.statusCode);
        _errorMessage = body['message'] ?? "Failed to create daily issue.";
        _isSuccess = false;
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _isSuccess = false;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateDailyIssue({
    required int dailyIssueId,
    required DateTime dailyIssueTime,
    required int createdBy,
    required String roomNumber,
    required int branchId,
    required String staffName,
    required String dailyIssueStatus,
    String? description,
    required String issueType,

    List<File> documentFiles = const [],
    List<int> docIdsToDelete = const [],
  })
  async {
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
      _isSuccess = false;
      notifyListeners();

      final List<update.DailyIssueDocument>? documents;
      if (documentFiles.isNotEmpty) {
        documents = [];
        for (final file in documentFiles) {
          final bytes = await file.readAsBytes();
          final base64String = base64Encode(bytes);
          String extension = path.extension(file.path).toLowerCase();
          String mimeType;
          switch (extension) {
            case '.pdf': mimeType = 'application/pdf'; break;
            case '.jpg':
            case '.jpeg': mimeType = 'image/jpeg'; break;
            case '.png': mimeType = 'image/png'; break;
            case '.doc': mimeType = 'application/msword'; break;
            case '.docx': mimeType = 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'; break;
            default: mimeType = 'application/octet-stream';
          }

          final fullBase64 = 'data:$mimeType;base64,$base64String';
          documents.add(update.DailyIssueDocument(
            docId: 0,
            document: fullBase64,
          ));
        }
      } else {
        documents = null;
      }

      final updateData = update.UpdateDailyIssue(
        dailyIssueId: dailyIssueId,
        dailyIssueTime: dailyIssueTime,
        createdBy: createdBy,
        roomNumber: roomNumber,
        branchId: branchId,
        staffName: staffName,
        dailyIssueStatus: dailyIssueStatus,
        description: description,
        dailyIssueDocuments: documents,
        docIdsToDelete: docIdsToDelete.isNotEmpty ? docIdsToDelete : null,
        issueType: issueType
      );

      log('Updating daily issue payload: ${updateData.toJson()}');

      final url = Uri.parse("${BaseUrl.apiUrl}DailyIssuesLog/UpdateDailyIssuesLog");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(updateData.toJson()),
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _isSuccess = true;
        _errorMessage = null;
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to update daily issue.";
        _isSuccess = false;
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _isSuccess = false;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> changetoCompleted(
      BuildContext context,

      {
    required int dailyIssueId,

  })
  async {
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
      _isSuccess = false;
      notifyListeners();





      final url = Uri.parse("${BaseUrl.apiUrl}DailyIssuesLog/ChangeToCompleted?dailyIssueLogId=${dailyIssueId}");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        // body: json.encode(),
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _isSuccess = true;
        _errorMessage = null;
        Navigator.push(context, MaterialPageRoute(builder: (context)=>DailyIssuesLogManagement()));
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to update daily issue.";
        _isSuccess = false;
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _isSuccess = false;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearState() {
    _isLoading = false;
    _errorMessage = null;
    _isSuccess = false;
    notifyListeners();
  }
}
