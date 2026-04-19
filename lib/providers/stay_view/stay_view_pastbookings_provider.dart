import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../../core/utils/constant.dart';
import '../../../core/utils/error_utils.dart';
import '../../models/stay_view/stay_view_pastbookings_model.dart';
import '../login/refresh_token_provider.dart';


class PastReservationByRoomPaginationProvider with ChangeNotifier {
  List<PastReservationRoomItem> _pastReservations = [];
  PastReservationPagination? _pagination;

  int _page = 1;
  bool _isLoading = false;
  String? _errorMessage;

  String? _bookingDate;
  int? _roomId;

  List<PastReservationRoomItem> get pastReservations => _pastReservations;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  PastReservationPagination? get pagination => _pagination;

  bool get hasMore =>
      _pagination != null &&
          _pagination!.page < _pagination!.totalPages;


  void setFilters({
    String? bookingDate,
    int? roomId,
  }) {
    _bookingDate = bookingDate;
    _roomId = roomId;
    notifyListeners();
  }

  void reset() {
    _pastReservations.clear();
    _pagination = null;
    _page = 1;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> fetchPastReservations({bool loadMore = false}) async {
    if (_isLoading) {
      return;
    }

    final tokenService = TokenService();
    final isTokenValid = await tokenService.ensureValidAccessToken();

    if (!isTokenValid) {
      _errorMessage = "Session expired. Please login again.";
      notifyListeners();
      return;
    }

    final accessToken = await tokenService.storage.read(key: 'access_token');
    final int pageToRequest = loadMore ? _page : 1;

    final request = PastReservationPaginationRequest(
      page: pageToRequest,
      limit: 20,
      bookingDate: _bookingDate,
      roomId: _roomId,
    );

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final url = Uri.parse("${BaseUrl.apiUrl}Booking/GetPastReservationByRooms",);

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null)
            "Authorization": "Bearer $accessToken",
        },
        body: json.encode(request.toJson()),
      );

      final decoded = json.decode(response.body);
      if (response.statusCode == 200) {
        final parsed = PastReservationPaginationResponse.fromJson(decoded);

        _pagination = parsed.pagination;

        if (loadMore) {
          _pastReservations.addAll(parsed.reservations);
          _page = pageToRequest + 1;
        } else {
          _pastReservations = parsed.reservations;
          _page = pageToRequest + 1;
        }
      } else {
        _errorMessage = decoded["message"] ?? "Failed to fetch reservations.";
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

}


