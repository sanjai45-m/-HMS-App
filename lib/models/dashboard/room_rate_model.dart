import 'dart:convert';

class RoomTypeImage {
  final int imageId;
  final String imagePath;

  RoomTypeImage({
    required this.imageId,
    required this.imagePath,
  });

  factory RoomTypeImage.fromJson(Map<String, dynamic> json) {
    return RoomTypeImage(
      imageId: (json['imageId'] as num).toInt(),
      imagePath: json['imagePath']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'imageId': imageId,
      'imagePath': imagePath,
    };
  }

  RoomTypeImage copyWith({
    int? imageId,
    String? imagePath,
  }) {
    return RoomTypeImage(
      imageId: imageId ?? this.imageId,
      imagePath: imagePath ?? this.imagePath,
    );
  }

  @override
  String toString() => 'RoomTypeImage(imageId: $imageId, imagePath: $imagePath)';
}

class RoomRate {
  final int roomTypeId;
  final String roomTypeName;
  final List<RoomTypeImage> roomTypeImages;
  final double price;
  final double discountPercentage;
  final double discountedPrice;
  final DateTime date;

  RoomRate({
    required this.roomTypeId,
    required this.roomTypeName,
    required this.roomTypeImages,
    required this.price,
    required this.discountPercentage,
    required this.discountedPrice,
    required this.date,
  });

  factory RoomRate.fromJson(Map<String, dynamic> json) {
    // parse images safely (can be empty or absent)
    final imagesJson = json['roomTypeImages'];
    final images = <RoomTypeImage>[];
    if (imagesJson is List) {
      images.addAll(imagesJson
          .where((e) => e != null)
          .map((e) => RoomTypeImage.fromJson(Map<String, dynamic>.from(e))));
    }

    return RoomRate(
      roomTypeId: (json['roomTypeId'] as num).toInt(),
      roomTypeName: json['roomTypeName']?.toString() ?? '',
      roomTypeImages: images,
      price: (json['price'] as num).toDouble(),
      discountPercentage: (json['discountPercentage'] as num).toDouble(),
      discountedPrice: (json['discountedPrice'] as num).toDouble(),
      date: DateTime.parse(json['date'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'roomTypeId': roomTypeId,
      'roomTypeName': roomTypeName,
      'roomTypeImages': roomTypeImages.map((e) => e.toJson()).toList(),
      'price': price,
      'discountPercentage': discountPercentage,
      'discountedPrice': discountedPrice,
      'date': date.toIso8601String(),
    };
  }

  RoomRate copyWith({
    int? roomTypeId,
    String? roomTypeName,
    List<RoomTypeImage>? roomTypeImages,
    double? price,
    double? discountPercentage,
    double? discountedPrice,
    DateTime? date,
  }) {
    return RoomRate(
      roomTypeId: roomTypeId ?? this.roomTypeId,
      roomTypeName: roomTypeName ?? this.roomTypeName,
      roomTypeImages: roomTypeImages ?? this.roomTypeImages,
      price: price ?? this.price,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      discountedPrice: discountedPrice ?? this.discountedPrice,
      date: date ?? this.date,
    );
  }

  @override
  String toString() {
    return 'RoomRate(roomTypeId: $roomTypeId, roomTypeName: $roomTypeName, '
        'images: ${roomTypeImages.length}, price: $price, discountPercentage: $discountPercentage, '
        'discountedPrice: $discountedPrice, date: $date)';
  }
}

/// Helper: parse from a List<dynamic> (decoded JSON)
List<RoomRate> roomRateListFromJsonList(List<dynamic> jsonList) {
  return jsonList
      .where((e) => e != null)
      .map((e) => RoomRate.fromJson(Map<String, dynamic>.from(e)))
      .toList();
}

/// Helper: parse from a JSON string
List<RoomRate> roomRateListFromJsonString(String jsonString) {
  final decoded = json.decode(jsonString);
  if (decoded is List) {
    return roomRateListFromJsonList(decoded);
  }
  throw FormatException('Expected JSON array');
}
