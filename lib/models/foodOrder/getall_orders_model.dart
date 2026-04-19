class GetAllOrdersModel {
  final List<OrderList> orderList;

  GetAllOrdersModel({required this.orderList});

  factory GetAllOrdersModel.fromJson(Map<String, dynamic> json) {
    return GetAllOrdersModel(
      orderList:
          (json['orderList'] as List<dynamic>?)
              ?.map((e) => OrderList.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {'orderList': orderList.map((e) => e.toJson()).toList()};
  }
}

class OrderList {
  final int orderId;
  final String orderNo;
  final String guestName;
  final int branchId;
  final int restaurantId;
  final int bookRoomMapId;
  final String branchName;
  final String restaurantName;
  final int phone;
  final String tableNo;
  final String roomNo;
  final String orderSource;
  final String specialInstructions;
  final double subTotal;
  final double totalPrice;
  final String createdDate;
  final int orderStatusId;
  final String orderStatusName;
  final List<FoodDetail> foodDetails;

  OrderList({
    required this.orderId,
    required this.orderNo,
    required this.guestName,
    required this.branchId,
    required this.restaurantId,
    required this.bookRoomMapId,
    required this.branchName,
    required this.restaurantName,
    required this.phone,
    required this.tableNo,
    required this.roomNo,
    required this.orderSource,
    required this.specialInstructions,
    required this.subTotal,
    required this.totalPrice,
    required this.createdDate,
    required this.orderStatusId,
    required this.orderStatusName,
    required this.foodDetails,
  });

  factory OrderList.fromJson(Map<String, dynamic> json) {
    return OrderList(
      orderId: json['orderId'] ?? 0,
      orderNo: json['orderNo'] ?? '',
      guestName: json['guestName'] ?? '',
      branchId: json['branchId'] ?? 0,
      restaurantId: json['restaurantId'] ?? 0,
      bookRoomMapId: json['bookRoomMapId'] ?? 0,
      branchName: json['branchName'] ?? '',
      restaurantName: json['restaurantName'] ?? '',
      phone: json['phone'] ?? 0,
      tableNo: json['tableNo'] ?? '',
      roomNo: json['roomNo'] ?? '',
      orderSource: json['orderSource'] ?? '',
      specialInstructions: json['specialInstructions'] ?? '',
      subTotal: (json['subTotal'] ?? 0).toDouble(),
      totalPrice: (json['totalPrice'] ?? 0).toDouble(),
      createdDate: json['createdDate'] ?? '',
      orderStatusId: json['orderStatusId'] ?? 0,
      orderStatusName: json['orderStatusName'] ?? '',
      foodDetails:
          (json['foodDetails'] as List<dynamic>?)
              ?.map((e) => FoodDetail.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'orderNo': orderNo,
      'guestName': guestName,
      'branchId': branchId,
      'restaurantId': restaurantId,
      'bookRoomMapId': bookRoomMapId,
      'branchName': branchName,
      'restaurantName': restaurantName,
      'phone': phone,
      'tableNo': tableNo,
      'roomNo': roomNo,
      'orderSource': orderSource,
      'specialInstructions': specialInstructions,
      'subTotal': subTotal,
      'totalPrice': totalPrice,
      'createdDate': createdDate,
      'orderStatusId': orderStatusId,
      'orderStatusName': orderStatusName,
      'foodDetails': foodDetails.map((e) => e.toJson()).toList(),
    };
  }
}

class FoodDetail {
  final int foodId;
  final String foodName;
  final String foodImage;
  final int quantity;
  final double price;
  final double discountedPrice;
  final double discountPercentage;
  final List<Tax> taxes;

  FoodDetail({
    required this.foodId,
    required this.foodName,
    required this.foodImage,
    required this.quantity,
    required this.price,
    required this.discountedPrice,
    required this.discountPercentage,
    required this.taxes,
  });

  factory FoodDetail.fromJson(Map<String, dynamic> json) {
    return FoodDetail(
      foodId: json['foodId'] ?? 0,
      foodName: json['foodName'] ?? '',
      foodImage: json['foodImage'] ?? '',
      quantity: json['quantity'] ?? 0,
      price: (json['price'] ?? 0).toDouble(),
      discountedPrice: (json['discountedPrice'] ?? 0).toDouble(),
      discountPercentage: (json['discountPercentage'] ?? 0).toDouble(),
      taxes:
          (json['taxes'] as List<dynamic>?)
              ?.map((e) => Tax.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'foodId': foodId,
      'foodName': foodName,
      'foodImage': foodImage,
      'quantity': quantity,
      'price': price,
      'discountedPrice': discountedPrice,
      'discountPercentage': discountPercentage,
      'taxes': taxes.map((e) => e.toJson()).toList(),
    };
  }
}

class Tax {
  final int taxId;
  final String taxName;
  final double taxPercentage;
  final double taxAmount;

  Tax({
    required this.taxId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxAmount,
  });

  factory Tax.fromJson(Map<String, dynamic> json) {
    return Tax(
      taxId: json['taxId'] ?? 0,
      taxName: json['taxName'] ?? '',
      taxPercentage: (json['taxPercentage'] ?? 0).toDouble(),
      taxAmount: (json['taxAmount'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'taxId': taxId,
      'taxName': taxName,
      'taxPercentage': taxPercentage,
      'taxAmount': taxAmount,
    };
  }
}
