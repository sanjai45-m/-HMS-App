import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../models/reviews/review_model.dart';
import '../login/refresh_token_provider.dart';

class ReviewProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<ReviewModel> _reviews = [];
  List<FeedbackModel> _feedbackList = [];

  int _page = 1;
  int _limit = 10;
  int _totalPages = 1;
  int _totalCount = 0;

  String _searchTerm = '';
  String _selectedRatingFilter = "By Rating";
  String _selectedRoomTypeFilter = "By RoomType";
  String _selectedOrderBy = 'createdDate';
  String _selectedOrder = 'desc';

  DateTime? _fromDate;
  DateTime? _toDate;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<ReviewModel> get reviews => _reviews;
  List<FeedbackModel> get feedbackList => _feedbackList;
  int get page => _page;
  int get limit => _limit;
  int get totalPages => _totalPages;
  int get totalCount => _totalCount;
  String get searchTerm => _searchTerm;
  String get selectedRatingFilter => _selectedRatingFilter;
  String get selectedRoomTypeFilter => _selectedRoomTypeFilter;
  String get selectedOrderBy => _selectedOrderBy;
  String get selectedOrder => _selectedOrder;
  DateTime? get fromDate => _fromDate;
  DateTime? get toDate => _toDate;

  // Setters for pagination
  void setPage(int newPage) {
    _page = newPage;
    notifyListeners();
  }

  void setLimit(int newLimit) {
    _limit = newLimit;
    _page = 1;
    notifyListeners();
  }

  // Setters for filters
  void setSearchTerm(String term) {
    _searchTerm = term;
    _page = 1;
    notifyListeners();
  }

  void setRatingFilter(String rating) {
    _selectedRatingFilter = rating;
    _page = 1;
    notifyListeners();
  }

  void setRoomTypeFilter(String roomType) {
    _selectedRoomTypeFilter = roomType;
    _page = 1;
    notifyListeners();
  }

  void setDateRange(DateTime? from, DateTime? to) {
    _fromDate = from;
    _toDate = to;
    _page = 1;
    notifyListeners();
  }

  void setSorting(String orderBy, String order) {
    _selectedOrderBy = orderBy;
    _selectedOrder = order;
    _page = 1;
    notifyListeners();
  }

  Future<bool> fetchReviews({bool loadMore = false}) async {
    print('--- Starting fetchReviews ---');

    if (!loadMore) {
      _page = 1;
    }

    try {
      print('Step 1: Ensuring token validity...');
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        print('Token is not valid. Aborting fetch.');
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      print('Step 2: Setting loading state and preparing request...');
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}Review/GetAllReviews");
      print('API Endpoint: $url');

      print('Step 3: Creating request body...');

      String? fromDateString;
      String? toDateString;

      if (_fromDate != null) {
        fromDateString = _fromDate!.toIso8601String();
      }
      if (_toDate != null) {
        toDateString = _toDate!.toIso8601String();
      }

      bool shouldGetAll =
          _selectedRatingFilter == "By Rating" &&
          _selectedRoomTypeFilter == "By RoomType" &&
          _searchTerm.isEmpty &&
          _fromDate == null &&
          _toDate == null;

      final request = GetAllReviewsRequest(
        pagination: PaginationRequest(page: _page, limit: _limit),
        filter: ReviewFilterRequest(
          orderBy: _selectedOrderBy,
          order: _selectedOrder,
          fromData: fromDateString,
          toData: toDateString,
          getAll: shouldGetAll,
        ),
      );

      final requestBody = json.encode(request.toJson());
      print('Request Body: $requestBody');

      print('Step 4: Making HTTP POST request...');
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: requestBody,
      );

      print(
        'Step 5: Received response with status code: ${response.statusCode}',
      );
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        print('Step 6: Parsing successful response...');
        final body = json.decode(response.body);

        final responseModel = GetAllReviewsResponse.fromJson(body);

        if (responseModel.data != null) {
          if (loadMore) {
            _reviews.addAll(responseModel.data!.reviews);
          } else {
            _reviews = responseModel.data!.reviews;
          }

          _feedbackList = _reviews
              .map((review) => review.toFeedbackModel())
              .toList();

          _applyAdditionalFilters();

          if (responseModel.data!.pagination != null) {
            _totalPages = responseModel.data!.pagination!.totalPages;
            _totalCount = responseModel.data!.pagination!.total;
          } else {
            _totalPages = 1;
            _totalCount = _reviews.length;
          }

          print(
            'Successfully fetched ${_reviews.length} reviews. Total: $_totalCount, Pages: $_totalPages',
          );
        } else {
          if (!loadMore) {
            _reviews = [];
            _feedbackList = [];
          }
          _totalPages = 1;
          _totalCount = 0;
          print('No data received from API');
        }
        return true;
      } else {
        print('Step 6: Handling error response...');
        final body = json.decode(response.body);
        _errorMessage =
            body['message'] ??
            "Failed to fetch reviews. Status: ${response.statusCode}";
        print('Error message set to: $_errorMessage');
        return false;
      }
    } catch (e, stackTrace) {
      print('Exception in fetchReviews: $e');
      print('Stack trace: $stackTrace');
      _errorMessage = 'Failed to load reviews. Please check your connection.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
      print('--- Finished fetchReviews ---');
    }
  }

  void _applyAdditionalFilters() {
    List<FeedbackModel> filtered = _reviews
        .map((review) => review.toFeedbackModel())
        .toList();

    // 1. Filter by Rating
    if (_selectedRatingFilter != "By Rating") {
      final ratingValue = int.tryParse(_selectedRatingFilter);
      if (ratingValue != null) {
        filtered = filtered.where((f) => f.rating == ratingValue).toList();
      }
    }

    // 2. Filter by Room Type (New Logic)
    if (_selectedRoomTypeFilter != "By RoomType") {
      filtered = filtered.where((f) {
        // Assuming your FeedbackModel or ReviewModel has a field for room name
        // If it's hardcoded in the card as "Deluxe Room", ensure your model maps it
        return f.roomNumber == _selectedRoomTypeFilter;
      }).toList();
    }

    // 3. Filter by Search
    if (_searchTerm.isNotEmpty) {
      final searchTerm = _searchTerm.toLowerCase();
      filtered = filtered
          .where(
            (f) =>
                f.guestName.toLowerCase().contains(searchTerm) ||
                f.feedbackText.toLowerCase().contains(searchTerm),
          )
          .toList();
    }

    _feedbackList = filtered;
  }

  Future<bool> loadMoreReviews() async {
    if (_page >= _totalPages || _isLoading) {
      return false;
    }

    _page++;
    return await fetchReviews(loadMore: true);
  }

  Future<void> refreshReviews() async {
    _page = 1;
    await fetchReviews();
  }

  List<String> getUniqueRatings() {
    return ["By Rating", "1", "2", "3", "4", "5"];
  }

  List<String> getRoomTypes() {
    return [
      "By RoomType",
      "Standard",
      "Deluxe",
      "Superior",
      "Suite",
      "Family Room",
    ];
  }

  void clearData() {
    _reviews = [];
    _feedbackList = [];
    _page = 1;
    _totalPages = 1;
    _totalCount = 0;
    _errorMessage = null;
    notifyListeners();
  }

  void resetFilters() {
    _searchTerm = '';
    _selectedRatingFilter = "By Rating";
    _selectedRoomTypeFilter = "By RoomType";
    _selectedOrderBy = 'createdDate';
    _selectedOrder = 'desc';
    _fromDate = null;
    _toDate = null;
    _page = 1;
    notifyListeners();
  }
}
