class GetAllReviewsRequest {
  final PaginationRequest pagination;
  final ReviewFilterRequest filter;

  GetAllReviewsRequest({required this.pagination, required this.filter});

  Map<String, dynamic> toJson() {
    return {'pagination': pagination.toJson(), 'filter': filter.toJson()};
  }
}

class PaginationRequest {
  final int page;
  final int limit;

  PaginationRequest({required this.page, required this.limit});

  Map<String, dynamic> toJson() {
    return {'page': page, 'limit': limit};
  }
}

class ReviewFilterRequest {
  final int? bookingId;
  final int? customerId;
  final String? fromData;
  final String? toData;
  final String? orderBy;
  final String? order;
  final bool getAll;

  ReviewFilterRequest({
    this.bookingId,
    this.customerId,
    this.fromData,
    this.toData,
    this.orderBy,
    this.order,
    required this.getAll,
  });

  Map<String, dynamic> toJson() {
    return {
      if (bookingId != null) 'bookingId': bookingId,
      if (customerId != null) 'customerId': customerId,
      if (fromData != null) 'fromData': fromData,
      if (toData != null) 'toData': toData,
      if (orderBy != null) 'orderBy': orderBy,
      if (order != null) 'order': order,
      'getAll': getAll,
    };
  }
}

class GetAllReviewsResponse {
  final String message;
  final ReviewData? data;

  GetAllReviewsResponse({required this.message, this.data});

  factory GetAllReviewsResponse.fromJson(Map<String, dynamic> json) {
    return GetAllReviewsResponse(
      message: json['message'] ?? '',
      data: json['data'] != null ? ReviewData.fromJson(json['data']) : null,
    );
  }
}

class ReviewData {
  final List<ReviewModel> reviews;
  final PaginationResponse? pagination;

  ReviewData({required this.reviews, this.pagination});

  factory ReviewData.fromJson(Map<String, dynamic> json) {
    // Handle case where reviews might be null or not a list
    List<ReviewModel> reviewsList = [];
    if (json['reviews'] != null && json['reviews'] is List) {
      reviewsList = (json['reviews'] as List)
          .map((reviewJson) => ReviewModel.fromJson(reviewJson))
          .toList();
    }

    // Handle case where pagination might be null
    PaginationResponse? paginationResponse;
    if (json['pagination'] != null && json['pagination'] is Map) {
      paginationResponse = PaginationResponse.fromJson(json['pagination']);
    }

    return ReviewData(reviews: reviewsList, pagination: paginationResponse);
  }
}

class ReviewModel {
  final int reviewId;
  final int bookingId;
  final double rating;
  final String description;
  final DateTime createdDate;
  final int customerId;
  final String customerName;
  final String customerImage;

  ReviewModel({
    required this.reviewId,
    required this.bookingId,
    required this.rating,
    required this.description,
    required this.createdDate,
    required this.customerId,
    required this.customerName,
    required this.customerImage,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    // Handle date parsing safely
    DateTime parseCreatedDate() {
      try {
        if (json['createdDate'] != null) {
          return DateTime.parse(json['createdDate']);
        }
      } catch (e) {
        print('Error parsing date: $e');
      }
      return DateTime.now();
    }

    return ReviewModel(
      reviewId: json['reviewId'] ?? 0,
      bookingId: json['bookingId'] ?? 0,
      rating: (json['rating'] ?? 0.0).toDouble(),
      description: json['description'] ?? '',
      createdDate: parseCreatedDate(),
      customerId: json['customerId'] ?? 0,
      customerName: json['customerName'] ?? 'Unknown Guest',
      customerImage: json['customerImage'] ?? '',
    );
  }

  // Convert to FeedbackModel for UI compatibility
  FeedbackModel toFeedbackModel() {
    return FeedbackModel(
      id: reviewId,
      guestName: customerName.isNotEmpty ? customerName : 'Unknown Guest',
      roomNumber: null, // Not available in API
      sentiment: _getSentimentFromRating(rating),
      feedbackText: description,
      date: createdDate,
      rating: rating.round(),
    );
  }

  String _getSentimentFromRating(double rating) {
    if (rating >= 4) return 'Positive';
    if (rating >= 3) return 'Neutral';
    return 'Negative';
  }
}

class PaginationResponse {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  PaginationResponse({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory PaginationResponse.fromJson(Map<String, dynamic> json) {
    return PaginationResponse(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      totalPages: json['totalPages'] ?? 1,
    );
  }
}

class FeedbackModel {
  final int id;
  final String guestName;
  final String? roomNumber;
  final String sentiment;
  final String feedbackText;
  final DateTime? date;
  final int? rating;

  FeedbackModel({
    required this.id,
    required this.guestName,
    this.roomNumber,
    required this.sentiment,
    required this.feedbackText,
    this.date,
    this.rating,
  });
}
